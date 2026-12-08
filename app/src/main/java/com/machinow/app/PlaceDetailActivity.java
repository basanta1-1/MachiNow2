package com.machinow.app;

import android.os.Bundle;
import android.os.Handler;
import android.os.Looper;
import android.view.View;
import android.widget.TextView;

import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;

/**
 * What a customer sees after tapping a restaurant. Read-only: only the restaurant's
 * own staff can change how busy it is.
 */
public class PlaceDetailActivity extends AppCompatActivity {

    public static final String EXTRA_PLACE_ID = "place_id";
    public static final String EXTRA_FROM_LAT = "from_lat";
    public static final String EXTRA_FROM_LNG = "from_lng";

    private PlaceStore store;
    private String placeId;

    private final Handler handler = new Handler(Looper.getMainLooper());
    private final Runnable ticker = new Runnable() {
        @Override
        public void run() {
            show();
            handler.postDelayed(this, 30_000); // pick up staff updates and "updated X min ago"
        }
    };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_detail);
        store = new PlaceStore(this);
        placeId = getIntent().getStringExtra(EXTRA_PLACE_ID);

        Place p = store.get(placeId);
        if (p == null) {
            finish();
            return;
        }
        if (getSupportActionBar() != null) {
            getSupportActionBar().setTitle(p.name);
            getSupportActionBar().setDisplayHomeAsUpEnabled(true);
        }
        double fromLat = getIntent().getDoubleExtra(EXTRA_FROM_LAT, LocationHelper.DEFAULT_LAT);
        double fromLng = getIntent().getDoubleExtra(EXTRA_FROM_LNG, LocationHelper.DEFAULT_LNG);
        double meters = p.distanceMetersFrom(fromLat, fromLng);
        ((TextView) findViewById(R.id.textDetailInfo)).setText(
                getString(R.string.card_meta, p.cuisine, p.area));
        ((TextView) findViewById(R.id.textDetailDistance)).setText(getString(R.string.distance_walk,
                Place.formatDistance(meters), Place.walkMinutes(meters)));
    }

    @Override
    protected void onResume() {
        super.onResume();
        handler.post(ticker);
    }

    @Override
    protected void onPause() {
        super.onPause();
        handler.removeCallbacks(ticker);
    }

    /** Reloads the restaurant (staff may have changed it) and fills the screen. */
    private void show() {
        Place p = store.get(placeId);
        if (p == null) return;

        TextView status = findViewById(R.id.textDetailStatus);
        TextView seats = findViewById(R.id.textDetailSeats);
        TextView waiting = findViewById(R.id.textDetailWaiting);
        TextView wait = findViewById(R.id.textDetailWait);
        TextView hours = findViewById(R.id.textDetailHours);
        TextView source = findViewById(R.id.textDetailSource);

        if (!p.managed) {
            status.setText(R.string.no_live);
            status.setTextColor(ContextCompat.getColor(this, R.color.status_closed));
            seats.setVisibility(View.GONE);
            waiting.setVisibility(View.GONE);
            wait.setVisibility(View.GONE);
            hours.setVisibility(View.GONE);
            source.setText(R.string.no_live_detail);
            return;
        }

        Place.Status s = p.status();
        status.setText(StatusUi.label(s));
        status.setTextColor(ContextCompat.getColor(this, StatusUi.color(s)));

        if (s == Place.Status.CLOSED) {
            seats.setText(R.string.closed_now);
            waiting.setVisibility(View.GONE);
            wait.setVisibility(View.GONE);
        } else {
            seats.setText(StatusUi.seatsText(this, p, true));
            if (p.countSeats) {
                waiting.setVisibility(View.VISIBLE);
                waiting.setText(getString(R.string.detail_waiting,
                        StatusUi.count(this, R.plurals.n_people, p.waiting)));
            } else {
                waiting.setVisibility(View.GONE);
            }
            wait.setVisibility(p.canSitNow() ? View.GONE : View.VISIBLE);
            wait.setText(getString(R.string.detail_wait, StatusUi.waitText(this, p)));
        }
        if (p.busyHours.isEmpty()) {
            hours.setVisibility(View.GONE);
        } else {
            hours.setVisibility(View.VISIBLE);
            hours.setText(getString(R.string.detail_hours, Place.formatHours(p.busyHours)));
        }
        source.setText(getString(R.string.live_detail,
                Place.formatAgo(p.updatedAtMillis, System.currentTimeMillis())));
    }

    @Override
    public boolean onSupportNavigateUp() {
        finish();
        return true;
    }
}
