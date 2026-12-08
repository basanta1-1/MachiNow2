package com.machinow.app;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;

/**
 * One restaurant and how busy it is right now.
 *
 * Two ways for staff to post it:
 *  - Quick (default): one tap on Seats free / Getting busy / Full. Made for busy staff.
 *  - Count seats (optional): exact seats taken and people waiting with − / + buttons.
 *
 * Only the restaurant's own staff change these numbers. Customers can only look.
 * No Android code in here, so all the rules can be tested on a normal computer.
 */
public class Place {

    public enum Status { QUIET, NORMAL, BUSY, FULL, CLOSED }

    /** What staff pick with one tap in quick mode. */
    public enum Level { FREE, BUSY, FULL }

    public String id;
    public String name;
    public String cuisine;    // e.g. "Indian curry", "Nepali momo"
    public String area;       // e.g. "Shibuya"
    public double lat, lng;

    public boolean open = true;
    public boolean managed;   // true = the restaurant itself set up the app and posts updates
    public long updatedAtMillis;

    // Quick mode
    public Level level = Level.FREE;

    // Optional exact counts (only used when countSeats is on)
    public boolean countSeats;
    public int seats;         // total seats
    public int seatsTaken;    // people eating right now
    public int waiting;       // people waiting at the door

    public int waitMinutes;   // wait time staff tell customers (0 = not posted / no wait)

    /** Hours of the day (0-23) that are usually busy, e.g. 12 means 12:00-13:00. */
    public List<Integer> busyHours = new ArrayList<>();

    public Place() { }

    /** Sample restaurant that posts with the quick buttons. */
    public static Place quick(String id, String name, String cuisine, String area, int seats,
                              Level level, int waitMinutes, int[] busy, long updatedAt,
                              double lat, double lng) {
        Place p = base(id, name, cuisine, area, seats, busy, updatedAt, lat, lng);
        p.level = level;
        p.waitMinutes = waitMinutes;
        return p;
    }

    /** Sample restaurant that counts seats exactly. */
    public static Place counted(String id, String name, String cuisine, String area, int seats,
                                int taken, int waiting, int waitMinutes, int[] busy,
                                long updatedAt, double lat, double lng) {
        Place p = base(id, name, cuisine, area, seats, busy, updatedAt, lat, lng);
        p.countSeats = true;
        p.seatsTaken = taken;
        p.waiting = waiting;
        p.waitMinutes = waitMinutes;
        return p;
    }

    private static Place base(String id, String name, String cuisine, String area, int seats,
                              int[] busy, long updatedAt, double lat, double lng) {
        Place p = new Place();
        p.id = id; p.name = name; p.cuisine = cuisine; p.area = area; p.seats = seats;
        for (int h : busy) p.busyHours.add(h);
        p.managed = true;
        p.updatedAtMillis = updatedAt; p.lat = lat; p.lng = lng;
        return p;
    }

    // ---------------- status ----------------

    public int seatsOpen() {
        return Math.max(0, seats - seatsTaken);
    }

    /**
     * Quick mode: straight from the button staff tapped.
     * Count mode: FULL if every seat is taken, BUSY if anyone waits or 80%+ taken,
     * NORMAL if 40%+ taken, otherwise QUIET.
     */
    public Status status() {
        if (!open) return Status.CLOSED;
        if (!countSeats) {
            switch (level) {
                case FULL: return Status.FULL;
                case BUSY: return Status.BUSY;
                default: return Status.QUIET;
            }
        }
        if (seats > 0 && seatsTaken >= seats) return Status.FULL;
        if (waiting > 0) return Status.BUSY;
        if (seats <= 0) return Status.NORMAL;
        double fill = (double) seatsTaken / seats;
        if (fill >= 0.8) return Status.BUSY;
        if (fill >= 0.4) return Status.NORMAL;
        return Status.QUIET;
    }

    /** True when customers can sit down right away. */
    public boolean canSitNow() {
        if (!countSeats) return level == Level.FREE;
        return seatsOpen() > 0 && waiting == 0;
    }

    /** Wait to show customers: 0 when they can sit right away, else the staff's number. */
    public int shownWaitMinutes() {
        if (!open || canSitNow()) return 0;
        return Math.max(0, waitMinutes);
    }

    /** True when customers can't sit right away but staff haven't posted a wait time. */
    public boolean waitNotPosted() {
        return open && !canSitNow() && waitMinutes <= 0;
    }

    // ---------------- staff buttons ----------------

    /** Quick button. Going back to "Seats free" also clears the wait time. */
    public void setLevel(Level l) {
        level = l;
        if (l == Level.FREE) waitMinutes = 0;
    }

    public void changeSeatsTaken(int delta) {
        seatsTaken = Math.max(0, Math.min(seats, seatsTaken + delta));
    }

    public void changeWaiting(int delta) {
        waiting = Math.max(0, waiting + delta);
    }

    /** Closing time: clear everything for tomorrow. */
    public void close() {
        open = false;
        level = Level.FREE;
        seatsTaken = 0;
        waiting = 0;
        waitMinutes = 0;
    }

    public Place copy() {
        Place p = new Place();
        p.id = id; p.name = name; p.cuisine = cuisine; p.area = area; p.lat = lat; p.lng = lng;
        p.open = open; p.managed = managed; p.updatedAtMillis = updatedAtMillis;
        p.level = level; p.countSeats = countSeats;
        p.seats = seats; p.seatsTaken = seatsTaken; p.waiting = waiting; p.waitMinutes = waitMinutes;
        p.busyHours = new ArrayList<>(busyHours);
        return p;
    }

    // ---------------- search and distance ----------------

    /**
     * Every word of the search must appear in the name, cuisine or area.
     * Words like "restaurant" or "food" are ignored, so "Nepali restaurant" finds Nepali places.
     */
    public boolean matches(String query) {
        if (query == null) return true;
        String all = (name + " " + cuisine + " " + area).toLowerCase(Locale.ROOT);
        for (String w : query.toLowerCase(Locale.ROOT).split("\\s+")) {
            if (w.isEmpty() || w.equals("restaurant") || w.equals("restaurants")
                    || w.equals("food") || w.equals("near") || w.equals("me")) continue;
            if (!all.contains(w)) return false;
        }
        return true;
    }

    public double distanceMetersFrom(double fromLat, double fromLng) {
        double r = 6371000.0;
        double dLat = Math.toRadians(lat - fromLat);
        double dLng = Math.toRadians(lng - fromLng);
        double a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
                + Math.cos(Math.toRadians(fromLat)) * Math.cos(Math.toRadians(lat))
                * Math.sin(dLng / 2) * Math.sin(dLng / 2);
        return 2 * r * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    }

    /** Walking minutes. GUESS: 80 m per minute, streets ~1.3x longer than a straight line. */
    public static int walkMinutes(double meters) {
        return (int) Math.max(1, Math.round(meters * 1.3 / 80.0));
    }

    // ---------------- text helpers ----------------

    /** [12,13,18,19,20] -> "12:00–14:00, 18:00–21:00" */
    public static String formatHours(List<Integer> hours) {
        if (hours == null || hours.isEmpty()) return "";
        List<Integer> h = new ArrayList<>(hours);
        Collections.sort(h);
        StringBuilder sb = new StringBuilder();
        int start = h.get(0), prev = start;
        for (int i = 1; i <= h.size(); i++) {
            if (i < h.size() && h.get(i) == prev + 1) {
                prev = h.get(i);
                continue;
            }
            if (sb.length() > 0) sb.append(", ");
            sb.append(start).append(":00–").append(prev + 1).append(":00");
            if (i < h.size()) {
                start = h.get(i);
                prev = start;
            }
        }
        return sb.toString();
    }

    public static String formatDistance(double meters) {
        if (meters < 1000) return Math.round(meters / 10.0) * 10 + " m";
        return String.format(Locale.US, "%.1f km", meters / 1000.0);
    }

    public static String formatWait(int minutes) {
        if (minutes <= 0) return "No wait";
        if (minutes < 60) return "about " + minutes + " min";
        int h = minutes / 60, m = minutes % 60;
        return "about " + (m == 0 ? h + "h" : h + "h " + m + "m");
    }

    public static String formatAgo(long updatedAtMillis, long nowMillis) {
        long min = Math.max(0, (nowMillis - updatedAtMillis) / 60000);
        if (min < 1) return "just now";
        if (min < 60) return min + " min ago";
        long h = min / 60;
        if (h < 24) return h + " h ago";
        return (h / 24) + " d ago";
    }
}
