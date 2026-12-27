import { initializeTestEnvironment, assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { doc, setDoc, getDoc, updateDoc, collection, getDocs, query, where, addDoc, serverTimestamp, Timestamp, deleteDoc, limit, increment, writeBatch } from 'firebase/firestore';
import fs from 'fs';

const env = await initializeTestEnvironment({
  projectId: 'demo-machinow',
  firestore: { rules: fs.readFileSync('../firestore.rules', 'utf8').replaceAll('ADMIN_EMAIL_HERE', 'admin@example.com'), host: '127.0.0.1', port: 8085 },
});
const shop = (id, extra = {}) => ({
  id, name: 'Everest Momo', area: 'Shibuya', cuisines: ['momo'], lat: 35.66, lng: 139.7,
  hasJoined: true, isOpen: true, updatedAt: 1765000000000, level: 'seatsFree', countsSeats: false,
  seats: 20, seatsTaken: 0, peopleWaiting: 0, waitMinutes: 0, busyHours: [12, 19], priceLevel: 1,
  isVerified: false, review: 'pending', phone: '', mapsUrl: '', createdAt: 1765000000000,
  specialDish: '', permitNumber: '', ...extra,
});
const contact = { phone: '03-0000-0000' };
const signUp = (db, id, extra = {}, details = contact) => writeBatch(db)
  .set(doc(db, 'restaurants', id), shop(id, extra)).set(doc(db, 'shopContacts', id), details).commit();
const owner = env.authenticatedContext('owner1', { firebase: { sign_in_provider: 'google.com' }, email: 'o@example.com', email_verified: true }).firestore();
const other = env.authenticatedContext('owner2', { firebase: { sign_in_provider: 'password' }, email: 'p@example.com' }).firestore();
const guest = env.authenticatedContext('guest1', { firebase: { sign_in_provider: 'anonymous' } }).firestore();
const admin = env.authenticatedContext('adm', { firebase: { sign_in_provider: 'google.com' }, email: 'admin@example.com', email_verified: true }).firestore();
const fakeAdmin = env.authenticatedContext('fake', { firebase: { sign_in_provider: 'password' }, email: 'admin@example.com', email_verified: false }).firestore();
const nobody = env.unauthenticatedContext().firestore();

let n = 0, bad = 0;
async function check(name, p) { n++; try { await p; console.log('ok  ', name); } catch (e) { bad++; console.log('FAIL', name, e.message.split('\n')[0]); } }

await check('guest cannot create a shop', assertFails(signUp(guest, 'guest1')));
await check('owner cannot create a shop under another id', assertFails(signUp(owner, 'owner2')));
await check('owner cannot create already-approved shop', assertFails(signUp(owner, 'owner1', { review: 'approved' })));
await check('owner cannot add unknown fields', assertFails(signUp(owner, 'owner1', { hack: 1 })));
await check('shop without a phone number refused', assertFails(setDoc(doc(owner, 'restaurants/owner1'), shop('owner1'))));
await check('shop with an empty phone number refused', assertFails(signUp(owner, 'owner1', {}, { phone: '' })));
await check('phone in the public document refused', assertFails(signUp(owner, 'owner1', { phone: '03-0000-0000' })));
await check('permit number in the public document refused', assertFails(signUp(owner, 'owner1', { permitNumber: '123' })));
await check('owner creates pending shop', assertSucceeds(signUp(owner, 'owner1')));
await check('guest cannot read pending shop', assertFails(getDoc(doc(guest, 'restaurants/owner1'))));
await check('owner reads own pending shop', assertSucceeds(getDoc(doc(owner, 'restaurants/owner1'))));
await check('owner reads own missing doc', assertSucceeds(getDoc(doc(other, 'restaurants/owner2'))));
await check('owner cannot approve self', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { review: 'approved' })));
await check('fake admin (unverified email) cannot approve', assertFails(updateDoc(doc(fakeAdmin, 'restaurants/owner1'), { review: 'approved', isVerified: true })));
await check('admin lists all shops', assertSucceeds(getDocs(collection(admin, 'restaurants'))));
await check('admin approves', assertSucceeds(updateDoc(doc(admin, 'restaurants/owner1'), { review: 'approved', isVerified: true })));
await check('guest reads approved shop', assertSucceeds(getDoc(doc(guest, 'restaurants/owner1'))));
await check('signed-out reads approved shop', assertSucceeds(getDoc(doc(nobody, 'restaurants/owner1'))));
await check('guest queries approved shops', assertSucceeds(getDocs(query(collection(guest, 'restaurants'), where('review', '==', 'approved')))));
await check('guest cannot list everything', assertFails(getDocs(collection(guest, 'restaurants'))));
await check('owner updates seats, stays approved', assertSucceeds(updateDoc(doc(owner, 'restaurants/owner1'), { seatsTaken: 10, level: 'gettingBusy', updatedAt: 1765000100000 })));
await check('owner cannot rename and stay approved', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { name: 'Scam Shop' })));
await check('owner renames -> pending ok', assertSucceeds(updateDoc(doc(owner, 'restaurants/owner1'), { name: 'Everest Momo 2', review: 'pending', isVerified: false })));
await check('other owner cannot edit', assertFails(updateDoc(doc(other, 'restaurants/owner1'), { seatsTaken: 1 })));
await check('owner seats over max refused', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { seats: 9999 })));
await check('guest cannot edit seats', assertFails(updateDoc(doc(guest, 'restaurants/owner1'), { seatsTaken: 1 })));

await check('guest sends support message', assertSucceeds(addDoc(collection(guest, 'support'), { uid: 'guest1', role: 'customer', topic: 'bug', text: 'help', contact: '', device: 'web', appVersion: '0.8.0', createdAt: serverTimestamp() })));
await check('support needs own uid', assertFails(addDoc(collection(guest, 'support'), { uid: 'x', role: 'customer', topic: 'bug', text: 'help', createdAt: serverTimestamp() })));
await check('guest cannot read support', assertFails(getDocs(collection(guest, 'support'))));
await check('owner cannot read support', assertFails(getDocs(query(collection(owner, 'support'), limit(1)))));
await check('admin reads support (admin probe)', assertSucceeds(getDocs(query(collection(admin, 'support'), limit(1)))));
await check('guest reports', assertSucceeds(addDoc(collection(guest, 'reports'), { reporterUid: 'guest1', targetId: 'owner1', reason: 'wrongInfo', createdAt: serverTimestamp() })));

// posts: owner1 is pending now; approve again first
await updateDoc(doc(admin, 'restaurants/owner1'), { review: 'approved', isVerified: true });

// The shop's page: hours, menu, phone switch, address and the demo label.
await check('owner shows a phone number nobody checked, refused', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { showPhone: true, phone: '090-9999-9999' })));
await check('owner adds hours, menu and phone, stays approved', assertSucceeds(updateDoc(doc(owner, 'restaurants/owner1'), { openHours: [660, 900, 1020, 1500], closedDays: [1], menu: 'Chicken momo ¥800\nThali set ¥1,200', showPhone: true, phone: '03-0000-0000' })));
await check('owner cannot change address and stay approved', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { address: '1-2-3 Oyamacho' })));
await check('address with a link refused', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { address: 'www.scam.com', review: 'pending', isVerified: false })));
await check('menu with a link refused', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { menu: 'Momo\nhttps://scam.com' })));
await check('menu too long refused', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { menu: 'x'.repeat(501) })));
await check('odd number of opening times refused', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { openHours: [660, 900, 1020] })));
await check('owner cannot mark own shop as demo', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { isDemo: true })));
await check('admin marks a shop as demo', assertSucceeds(updateDoc(doc(admin, 'restaurants/owner1'), { isDemo: true })));
await check('owner updates seats on a demo shop', assertSucceeds(updateDoc(doc(owner, 'restaurants/owner1'), { seatsTaken: 3 })));
await check('owner cannot remove the demo label', assertFails(updateDoc(doc(owner, 'restaurants/owner1'), { isDemo: false })));
await check('new shop cannot start as demo', assertFails(signUp(other, 'owner2', { isDemo: true })));
await check('owner adds address -> pending ok', assertSucceeds(updateDoc(doc(owner, 'restaurants/owner1'), { address: '1-2-3 Oyamacho, Itabashi-ku', review: 'pending', isVerified: false })));
await updateDoc(doc(admin, 'restaurants/owner1'), { review: 'approved', isVerified: true });
await check('post without a photo refused', assertFails(addDoc(collection(owner, 'posts'), { restaurantId: 'owner1', kind: 'special', text: 'Jhol momo today', createdAt: serverTimestamp() })));
await check('approved owner posts', assertSucceeds(addDoc(collection(owner, 'posts'), { restaurantId: 'owner1', kind: 'special', text: 'Jhol momo today', createdAt: serverTimestamp(), hasPhoto: true })));
await check('post with link refused', assertFails(addDoc(collection(owner, 'posts'), { restaurantId: 'owner1', kind: 'offer', text: 'see www.scam.com', createdAt: serverTimestamp(), hasPhoto: true })));
await check('post too long refused', assertFails(addDoc(collection(owner, 'posts'), { restaurantId: 'owner1', kind: 'news', text: 'x'.repeat(141), createdAt: serverTimestamp(), hasPhoto: true })));
await check('pending owner cannot post', assertFails(addDoc(collection(other, 'posts'), { restaurantId: 'owner2', kind: 'news', text: 'hi', createdAt: serverTimestamp(), hasPhoto: true })));
await check('guest cannot post', assertFails(addDoc(collection(guest, 'posts'), { restaurantId: 'guest1', kind: 'news', text: 'hi', createdAt: serverTimestamp(), hasPhoto: true })));
const old = Timestamp.fromMillis(Date.now() - 25 * 3600 * 1000);
await env.withSecurityRulesDisabled(async (c) => setDoc(doc(c.firestore(), 'posts/old'), { restaurantId: 'owner1', kind: 'news', text: 'old', createdAt: old }));
await check('guest cannot read expired post', assertFails(getDoc(doc(guest, 'posts/old'))));
await check('guest reads fresh posts query', assertSucceeds(getDocs(query(collection(guest, 'posts'), where('createdAt', '>', Timestamp.fromMillis(Date.now() - 23 * 3600 * 1000))))));
await check('unknown collection denied', assertFails(setDoc(doc(owner, 'users/owner1'), { a: 1 })));
await check('owner writes own check photos', assertSucceeds(setDoc(doc(owner, 'shopChecks/owner1'), { permit: 'abc' })));
await check('guest cannot read check photos', assertFails(getDoc(doc(guest, 'shopChecks/owner1'))));

await check('owner saves own cover photo', assertSucceeds(setDoc(doc(owner, 'photos/owner1'), { data: 'abc', owner: 'owner1' })));
await check('owner cannot save another shop cover', assertFails(setDoc(doc(owner, 'photos/owner2'), { data: 'abc', owner: 'owner1' })));
await check('guest cannot save a photo', assertFails(setDoc(doc(guest, 'photos/guest1'), { data: 'abc', owner: 'guest1' })));
await check('guest sees cover photo', assertSucceeds(getDoc(doc(guest, 'photos/owner1'))));
await check('owner saves post photo', assertSucceeds(setDoc(doc(owner, 'photos/post-' + 'a'.repeat(32)), { data: 'abc', owner: 'owner1' })));
await check('other cannot overwrite post photo', assertFails(setDoc(doc(other, 'photos/post-' + 'a'.repeat(32)), { data: 'x', owner: 'owner2' })));
await check('photo too big refused', assertFails(setDoc(doc(owner, 'photos/owner1'), { data: 'x'.repeat(500001), owner: 'owner1' })));
await check('post with hasPhoto ok', assertSucceeds(setDoc(doc(owner, 'posts/' + 'b'.repeat(32)), { restaurantId: 'owner1', kind: 'news', text: 'New menu', createdAt: serverTimestamp(), hasPhoto: true })));
await check('admin reads check photos', assertSucceeds(getDoc(doc(admin, 'shopChecks/owner1'))));
await check('guest counts a view', assertSucceeds(setDoc(doc(guest, 'insights/owner1/days/2026-12-11'), { view: increment(1) }, { merge: true })));
await check('guest counts another view', assertSucceeds(setDoc(doc(guest, 'insights/owner1/days/2026-12-11'), { view: increment(1) }, { merge: true })));
await check('cannot add 5 at once', assertFails(setDoc(doc(guest, 'insights/owner1/days/2026-12-11'), { view: increment(5) }, { merge: true })));
await check('cannot set a count', assertFails(setDoc(doc(guest, 'insights/owner1/days/2026-12-11'), { share: 100 }, { merge: true })));
await check('owner cannot count own shop', assertFails(setDoc(doc(owner, 'insights/owner1/days/2026-12-11'), { view: increment(1) }, { merge: true })));
await check('owner reads own insights', assertSucceeds(getDocs(collection(owner, 'insights/owner1/days'))));
await check('guest cannot read insights', assertFails(getDocs(collection(guest, 'insights/owner1/days'))));
await check('new user can send support', assertSucceeds(addDoc(collection(guest, 'support'), { uid: 'guest1', role: 'new', topic: 'bug', text: 'hi', createdAt: serverTimestamp() })));
// Launch security review (2026-12-11)
await check('owner without a shop cannot save post photo', assertFails(setDoc(doc(other, 'photos/post-' + 'c'.repeat(32)), { data: 'abc', owner: 'owner2' })));
await check('guest cannot save post photo', assertFails(setDoc(doc(guest, 'photos/post-' + 'd'.repeat(32)), { data: 'abc', owner: 'guest1' })));
await check('signed-out cannot read posts', assertFails(getDocs(query(collection(nobody, 'posts'), where('createdAt', '>', Timestamp.fromMillis(Date.now() - 23 * 3600 * 1000))))));
await check('signed-out cannot report', assertFails(addDoc(collection(nobody, 'reports'), { reporterUid: 'x', targetId: 'owner1', reason: 'spam', createdAt: serverTimestamp() })));
await check('guest cannot read reports', assertFails(getDocs(collection(guest, 'reports'))));
await check('second owner creates pending shop', assertSucceeds(signUp(other, 'owner2')));
await check('owner cannot mark self verified', assertFails(updateDoc(doc(other, 'restaurants/owner2'), { isVerified: true })));
await check('pending owner still cannot save post photo', assertFails(setDoc(doc(other, 'photos/post-' + 'e'.repeat(32)), { data: 'abc', owner: 'owner2' })));
await check('other owner cannot delete shop', assertFails(deleteDoc(doc(other, 'restaurants/owner1'))));
await check('guest cannot delete a post', assertFails(deleteDoc(doc(guest, 'posts/' + 'b'.repeat(32)))));
await check('guest cannot edit a post', assertFails(updateDoc(doc(owner, 'posts/' + 'b'.repeat(32)), { text: 'changed' })));
await check('fake admin cannot read support', assertFails(getDocs(query(collection(fakeAdmin, 'support'), limit(1)))));
await check('admin reads reports', assertSucceeds(getDocs(collection(admin, 'reports'))));
await check('guest reports with a note', assertSucceeds(addDoc(collection(guest, 'reports'), { reporterUid: 'guest1', targetId: 'owner1', reason: 'other', note: 'Closed since May', createdAt: serverTimestamp() })));
await check('report note cannot hold a link', assertFails(addDoc(collection(guest, 'reports'), { reporterUid: 'guest1', targetId: 'owner1', reason: 'other', note: 'see\nscam.example.com/x', createdAt: serverTimestamp() })));
await check('report note over 500 refused', assertFails(addDoc(collection(guest, 'reports'), { reporterUid: 'guest1', targetId: 'owner1', reason: 'other', note: 'x'.repeat(501), createdAt: serverTimestamp() })));
const warning = (extra = {}) => ({ message: 'Please keep seats up to date.', count: 1, createdAt: serverTimestamp(), seenAt: null, ...extra });
await check('owner cannot warn self', assertFails(setDoc(doc(owner, 'warnings/owner1'), warning())));
await check('guest cannot warn', assertFails(setDoc(doc(guest, 'warnings/owner1'), warning())));
await check('admin warning with a link refused', assertFails(setDoc(doc(admin, 'warnings/owner1'), warning({ message: 'go to https://x.io' }))));
await check('admin warning extra field refused', assertFails(setDoc(doc(admin, 'warnings/owner1'), warning({ hack: 1 }))));
await check('admin warns owner', assertSucceeds(setDoc(doc(admin, 'warnings/owner1'), warning())));
await check('owner reads own warning', assertSucceeds(getDoc(doc(owner, 'warnings/owner1'))));
await check('other owner cannot read warning', assertFails(getDoc(doc(other, 'warnings/owner1'))));
await check('guest cannot read warning', assertFails(getDoc(doc(guest, 'warnings/owner1'))));
await check('owner cannot change the message', assertFails(updateDoc(doc(owner, 'warnings/owner1'), { message: 'nothing', seenAt: serverTimestamp() })));
await check('owner cannot reset the count', assertFails(updateDoc(doc(owner, 'warnings/owner1'), { count: 0 })));
await check('owner marks warning seen', assertSucceeds(updateDoc(doc(owner, 'warnings/owner1'), { seenAt: serverTimestamp() })));
await check('admin warns again', assertSucceeds(setDoc(doc(admin, 'warnings/owner1'), warning({ count: 2 }))));
await check('admin lists warnings', assertSucceeds(getDocs(collection(admin, 'warnings'))));
await check('admin dismisses a report', assertSucceeds(getDocs(collection(admin, 'reports')).then((s) => deleteDoc(doc(admin, 'reports', s.docs[0].id)))));

// Phone and permit numbers: the owner and the admin only.
await check('guest cannot read a contact', assertFails(getDoc(doc(guest, 'shopContacts/owner1'))));
await check('signed-out cannot read a contact', assertFails(getDoc(doc(nobody, 'shopContacts/owner1'))));
await check('other owner cannot read a contact', assertFails(getDoc(doc(other, 'shopContacts/owner1'))));
await check('other owner cannot list contacts', assertFails(getDocs(collection(other, 'shopContacts'))));
await check('fake admin cannot list contacts', assertFails(getDocs(collection(fakeAdmin, 'shopContacts'))));
await check('owner reads own contact', assertSucceeds(getDoc(doc(owner, 'shopContacts/owner1'))));
await check('admin lists contacts', assertSucceeds(getDocs(collection(admin, 'shopContacts'))));
await check('other owner cannot write a contact', assertFails(setDoc(doc(other, 'shopContacts/owner1'), contact)));
await check('contact with unknown fields refused', assertFails(setDoc(doc(owner, 'shopContacts/owner1'), { ...contact, hack: 1 })));
await check('approved owner cannot change the phone alone', assertFails(setDoc(doc(owner, 'shopContacts/owner1'), { phone: '090-1111-1111' })));
await check('approved owner cannot delete the contact', assertFails(deleteDoc(doc(owner, 'shopContacts/owner1'))));
await check('owner hides the phone, stays approved', assertSucceeds(updateDoc(doc(owner, 'restaurants/owner1'), { showPhone: false, phone: '' })));
await check('new phone with the shop back in review ok', assertSucceeds(writeBatch(owner)
  .set(doc(owner, 'shopContacts/owner1'), { phone: '090-1111-1111' })
  .update(doc(owner, 'restaurants/owner1'), { review: 'pending', isVerified: false }).commit()));
// A shop saved by an older app, with its numbers in the public document.
const oldApp = env.authenticatedContext('owner3', { firebase: { sign_in_provider: 'google.com' }, email: 'q@example.com', email_verified: true }).firestore();
const makeOld = (id) => env.withSecurityRulesDisabled((c) => setDoc(doc(c.firestore(), 'restaurants', id), shop(id, { review: 'approved', isVerified: true, phone: '03-3333-3333', permitNumber: '99' })));
const move = (db, id, details) => writeBatch(db).set(doc(db, 'shopContacts', id), details)
  .set(doc(db, 'restaurants', id), shop(id, { review: 'approved', isVerified: true })).commit();
await makeOld('owner3');
await makeOld('owner4');
await check('owner cannot swap the number while moving it', assertFails(move(oldApp, 'owner3', { phone: '090-2222-2222', permitNumber: '99' })));
await check('owner moves old numbers, stays approved', assertSucceeds(move(oldApp, 'owner3', { phone: '03-3333-3333', permitNumber: '99' })));
await check('admin moves old numbers', assertSucceeds(move(admin, 'owner4', { phone: '03-3333-3333', permitNumber: '99' })));
await check('admin deletes a shop and its contact', assertSucceeds(writeBatch(admin).delete(doc(admin, 'restaurants/owner4')).delete(doc(admin, 'shopContacts/owner4')).commit()));

// Account deletion: everything the owner stored can be found and removed.
await check('owner lists all own posts, even old ones', assertSucceeds(getDocs(query(collection(owner, 'posts'), where('restaurantId', '==', 'owner1')))));
await check('other owner cannot list owner posts without the 24h filter', assertFails(getDocs(query(collection(other, 'posts'), where('restaurantId', '==', 'owner1')))));
await check('owner lists own photos', assertSucceeds(getDocs(query(collection(owner, 'photos'), where('owner', '==', 'owner1')))));
await check('other owner cannot delete check photos', assertFails(deleteDoc(doc(other, 'shopChecks/owner1'))));
await check('owner deletes own check photos', assertSucceeds(deleteDoc(doc(owner, 'shopChecks/owner1'))));
await check('guest cannot delete insights', assertFails(deleteDoc(doc(guest, 'insights/owner1/days/2026-12-11'))));
await check('other owner cannot delete insights', assertFails(deleteDoc(doc(other, 'insights/owner1/days/2026-12-11'))));
await check('owner deletes own insights', assertSucceeds(deleteDoc(doc(owner, 'insights/owner1/days/2026-12-11'))));
await check('other owner cannot delete warning', assertFails(deleteDoc(doc(other, 'warnings/owner1'))));
await check('owner deletes own warning', assertSucceeds(deleteDoc(doc(owner, 'warnings/owner1'))));
await check('owner deletes own shop and contact', assertSucceeds(writeBatch(owner).delete(doc(owner, 'restaurants/owner1')).delete(doc(owner, 'shopContacts/owner1')).commit()));

console.log(`\n${n - bad}/${n} passed`);
await env.cleanup();
process.exit(bad ? 1 : 0);
