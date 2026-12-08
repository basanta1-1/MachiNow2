package com.machinow.app;

import android.Manifest;
import android.content.Context;
import android.content.pm.PackageManager;
import android.location.Location;
import android.location.LocationManager;

import androidx.core.content.ContextCompat;

/** Gets the phone's last known position with Android's own free LocationManager. */
public final class LocationHelper {

    // Fallback "you are here": Shibuya Station.
    public static final double DEFAULT_LAT = 35.6580;
    public static final double DEFAULT_LNG = 139.7016;

    private LocationHelper() { }

    public static boolean hasPermission(Context c) {
        return ContextCompat.checkSelfPermission(c, Manifest.permission.ACCESS_COARSE_LOCATION)
                == PackageManager.PERMISSION_GRANTED;
    }

    /** Newest known position, or null if there is none or no permission. */
    public static Location lastKnown(Context c) {
        if (!hasPermission(c)) return null;
        LocationManager lm = (LocationManager) c.getSystemService(Context.LOCATION_SERVICE);
        if (lm == null) return null;
        Location best = null;
        for (String provider : lm.getProviders(true)) {
            try {
                Location l = lm.getLastKnownLocation(provider);
                if (l != null && (best == null || l.getTime() > best.getTime())) best = l;
            } catch (SecurityException ignored) {
                // permission was removed while running
            }
        }
        return best;
    }
}
