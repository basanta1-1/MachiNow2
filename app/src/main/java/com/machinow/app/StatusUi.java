package com.machinow.app;

import android.content.Context;

// label and color for each status, shared by every screen
public final class StatusUi {
    private StatusUi() { }

    public static int label(Place.Status s) {
        switch (s) {
            case FULL: return R.string.status_full;
            case BUSY: return R.string.status_busy;
            case NORMAL: return R.string.status_normal;
            case CLOSED: return R.string.status_closed;
            default: return R.string.status_quiet;
        }
    }

    public static int color(Place.Status s) {
        switch (s) {
            case FULL: return R.color.status_busy;
            case BUSY: return R.color.status_getting_busy;
            case NORMAL: return R.color.status_normal;
            case CLOSED: return R.color.status_closed;
            default: return R.color.status_quiet;
        }
    }

    // "1 person" / "3 people", "1 seat" / "4 seats", using a plurals resource
    public static String count(Context c, int pluralsId, int n) {
        return c.getResources().getQuantityString(pluralsId, n, n);
    }

    // the seats line customers read
    public static String seatsText(Context c, Place p, boolean detail) {
        if (!p.countSeats) {
            switch (p.level) {
                case FULL: return c.getString(R.string.quick_full_text);
                case BUSY: return c.getString(R.string.quick_busy_text);
                default: return c.getString(R.string.quick_free_text);
            }
        }
        if (p.status() == Place.Status.FULL) {
            return detail
                    ? c.getString(R.string.detail_full, p.seatsTaken, p.seats)
                    : c.getString(R.string.card_full, p.seats, count(c, R.plurals.n_people, p.waiting));
        }
        return detail
                ? c.getString(R.string.detail_open, count(c, R.plurals.n_people, p.seatsTaken),
                        p.seats, count(c, R.plurals.n_seats, p.seatsOpen()))
                : c.getString(R.string.card_open, p.seatsOpen(), p.seats,
                        count(c, R.plurals.n_people, p.waiting));
    }

    // wait text for customers: "No wait", "about 20 min", or "ask at the restaurant"
    public static String waitText(Context c, Place p) {
        if (p.waitNotPosted()) return c.getString(R.string.wait_not_posted);
        return Place.formatWait(p.shownWaitMinutes());
    }
}
