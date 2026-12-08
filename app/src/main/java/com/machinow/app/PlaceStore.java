package com.machinow.app;

import android.content.Context;
import android.content.SharedPreferences;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * Keeps all restaurants on this phone only (SharedPreferences, saved as JSON).
 * No server yet: every phone has its own copy, so customer and restaurant sides
 * only "talk" when both are used on the same phone. Later this class can be swapped
 * for one that talks to a real backend, and the screens will not need to change.
 */
public class PlaceStore {

    private static final String PREFS = "machinow";
    private static final String KEY = "places_v6"; // v6: quick status buttons, no held spots
    private static final String KEY_MY_SHOP = "my_shop_id_v6";
    private static final String KEY_CUSTOMER = "customer_name";

    private final SharedPreferences prefs;

    public PlaceStore(Context context) {
        prefs = context.getApplicationContext().getSharedPreferences(PREFS, Context.MODE_PRIVATE);
    }

    /** All restaurants saved on this phone. */
    public List<Place> getAll() {
        String json = prefs.getString(KEY, null);
        List<Place> list;
        if (json == null) {
            list = mockPlaces();
            saveAll(list);
            return list;
        }
        try {
            list = new ArrayList<>();
            JSONArray arr = new JSONArray(json);
            for (int i = 0; i < arr.length(); i++) list.add(fromJson(arr.getJSONObject(i)));
        } catch (JSONException e) {
            list = mockPlaces();
            saveAll(list);
            return list;
        }
        return list;
    }

    public Place get(String id) {
        if (id == null) return null;
        for (Place p : getAll()) {
            if (p.id.equals(id)) return p;
        }
        return null;
    }

    /** Saves a changed restaurant, or adds it if it is new. */
    public void save(Place changed) {
        List<Place> all = getAll();
        boolean found = false;
        for (int i = 0; i < all.size(); i++) {
            if (all.get(i).id.equals(changed.id)) {
                all.set(i, changed);
                found = true;
            }
        }
        if (!found) all.add(changed);
        saveAll(all);
    }

    public static String newId() {
        return UUID.randomUUID().toString();
    }

    // ---- which restaurant this phone manages ----

    public String getMyShopId() {
        return prefs.getString(KEY_MY_SHOP, null);
    }

    public void setMyShopId(String id) {
        prefs.edit().putString(KEY_MY_SHOP, id).apply();
    }

    // ---- customer "sign in" (local only, no real account yet) ----

    public String getCustomerName() {
        return prefs.getString(KEY_CUSTOMER, null);
    }

    public void setCustomerName(String name) {
        if (name == null) prefs.edit().remove(KEY_CUSTOMER).apply();
        else prefs.edit().putString(KEY_CUSTOMER, name).apply();
    }

    /** Puts the sample data back and forgets this phone's restaurant. */
    public void reset() {
        saveAll(mockPlaces());
        prefs.edit().remove(KEY_MY_SHOP).apply();
    }

    private void saveAll(List<Place> places) {
        JSONArray arr = new JSONArray();
        try {
            for (Place p : places) arr.put(toJson(p));
        } catch (JSONException e) {
            throw new RuntimeException(e);
        }
        prefs.edit().putString(KEY, arr.toString()).apply();
    }

    private static JSONObject toJson(Place p) throws JSONException {
        JSONObject o = new JSONObject();
        o.put("id", p.id);
        o.put("name", p.name);
        o.put("cuisine", p.cuisine);
        o.put("area", p.area);
        o.put("lat", p.lat);
        o.put("lng", p.lng);
        o.put("level", p.level.name());
        o.put("countSeats", p.countSeats);
        o.put("seats", p.seats);
        o.put("seatsTaken", p.seatsTaken);
        o.put("waiting", p.waiting);
        o.put("waitMinutes", p.waitMinutes);
        o.put("open", p.open);
        o.put("managed", p.managed);
        o.put("updatedAt", p.updatedAtMillis);
        JSONArray hours = new JSONArray();
        for (Integer h : p.busyHours) hours.put(h);
        o.put("busyHours", hours);
        return o;
    }

    private static Place fromJson(JSONObject o) throws JSONException {
        Place p = new Place();
        p.id = o.getString("id");
        p.name = o.getString("name");
        p.cuisine = o.optString("cuisine", "");
        p.area = o.optString("area", "");
        p.lat = o.optDouble("lat", 0);
        p.lng = o.optDouble("lng", 0);
        try {
            p.level = Place.Level.valueOf(o.optString("level", "FREE"));
        } catch (IllegalArgumentException e) {
            p.level = Place.Level.FREE;
        }
        p.countSeats = o.optBoolean("countSeats", false);
        p.seats = o.optInt("seats");
        p.seatsTaken = o.optInt("seatsTaken");
        p.waiting = o.optInt("waiting");
        p.waitMinutes = o.optInt("waitMinutes");
        p.open = o.optBoolean("open", true);
        p.managed = o.optBoolean("managed", false);
        p.updatedAtMillis = o.optLong("updatedAt");
        JSONArray hours = o.optJSONArray("busyHours");
        if (hours != null) {
            for (int i = 0; i < hours.length(); i++) p.busyHours.add(hours.getInt(i));
        }
        return p;
    }

    /**
     * SAMPLE data so the app has something to show. All names, numbers and positions are
     * made up (rough spots around Shibuya, Ebisu, Shinjuku and Shin-Okubo, Tokyo).
     * Most use the quick buttons; two count seats exactly, to show both kinds.
     */
    private static List<Place> mockPlaces() {
        long now = System.currentTimeMillis();
        long m = 60_000L;
        int[] lunchDinner = {12, 13, 18, 19, 20};
        int[] dinner = {18, 19, 20, 21};
        Place.Level FREE = Place.Level.FREE, BUSY = Place.Level.BUSY, FULL = Place.Level.FULL;
        List<Place> l = new ArrayList<>();
        // quick:   id, name, cuisine, area, seats, level, wait min, busy hours, updated, lat, lng
        // counted: id, name, cuisine, area, seats, taken, waiting, wait min, busy hours, updated, lat, lng
        l.add(Place.quick("1", "Spice Garden Shibuya", "Indian curry", "Shibuya", 20, FREE, 0, lunchDinner, now - 2 * m, 35.6595, 139.6990));
        l.add(Place.quick("2", "Himalaya Momo House", "Nepali momo", "Shibuya", 16, BUSY, 10, dinner, now - 6 * m, 35.6610, 139.7005));
        l.add(Place.counted("3", "Taj Curry House Dogenzaka", "Indian curry", "Shibuya", 14, 14, 3, 20, lunchDinner, now - 4 * m, 35.6568, 139.6962));
        l.add(Place.quick("4", "Everest Kitchen Ebisu", "Nepali & Indian", "Ebisu", 30, FREE, 0, lunchDinner, now - 12 * m, 35.6475, 139.7095));
        l.add(Place.counted("5", "Namaste Curry Ebisu", "Indian Nepali curry", "Ebisu", 24, 8, 0, 0, new int[]{12, 19, 20}, now - 11 * m, 35.6480, 139.7090));
        l.add(Place.quick("6", "Kathmandu Dining", "Nepali dal bhat", "Shin-Okubo", 22, FULL, 30, dinner, now - 3 * m, 35.7013, 139.7000));
        l.add(Place.quick("7", "Biryani Palace Shinjuku", "Indian biryani", "Shinjuku", 26, BUSY, 0, lunchDinner, now - 8 * m, 35.6910, 139.7010));
        Place delhi = Place.quick("8", "Delhi Darbar Shinjuku", "Indian curry", "Shinjuku", 0, FREE, 0, new int[]{}, 0, 35.6905, 139.7005);
        delhi.managed = false; // hasn't joined yet: shows "No live data"
        l.add(delhi);
        return l;
    }
}
