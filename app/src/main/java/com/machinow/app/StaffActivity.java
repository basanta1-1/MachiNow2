package com.machinow.app;

import android.content.Intent;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.view.View;
import android.widget.Button;
import android.widget.TextView;

import androidx.appcompat.app.AppCompatActivity;
import androidx.core.content.ContextCompat;

import com.google.android.material.button.MaterialButton;
import com.google.android.material.chip.Chip;
import com.google.android.material.chip.ChipGroup;
import com.google.android.material.switchmaterial.SwitchMaterial;

/**
 * Restaurant side, step 2: the live screen staff keep open.
 * Made to take one tap: Seats free / Getting busy / Full, plus an optional wait time.
 * Restaurants that want more detail can turn on "Count seats exactly".
 * Every tap is saved at once.
 */
public class StaffActivity extends AppCompatActivity {

    /** Wait times staff can pick with one tap. 0 = "Not sure". */
    private static final int[] WAIT_CHOICES = {0, 10, 20, 30, 45, 60};

    private PlaceStore store;
    private Place place;
    private Place beforeLastTap; // for Undo

    private TextView textStatus, textSeats, textSeatsOpen, textWaiting;
    private View sectionQuick, sectionCounts, sectionWait;
    private MaterialButton btnFree, btnBusy, btnFull;
    private ChipGroup chipsWait;
    private Button btnUndo;
    private SwitchMaterial openSwitch, countsSwitch;
    private boolean updatingUi;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_staff);
        store = new PlaceStore(this);
        place = store.get(store.getMyShopId());
        if (place == null) {
            startActivity(new Intent(this, SetupActivity.class));
            finish();
            return;
        }
        if (getSupportActionBar() != null) {
            getSupportActionBar().setDisplayHomeAsUpEnabled(true);
        }

        textStatus = findViewById(R.id.textStaffStatus);
        textSeats = findViewById(R.id.textSeatsValue);
        textSeatsOpen = findViewById(R.id.textSeatsOpen);
        textWaiting = findViewById(R.id.textWaitingValue);
        sectionQuick = findViewById(R.id.sectionQuick);
        sectionCounts = findViewById(R.id.sectionCounts);
        sectionWait = findViewById(R.id.sectionWait);
        btnFree = findViewById(R.id.btnFree);
        btnBusy = findViewById(R.id.btnBusy);
        btnFull = findViewById(R.id.btnFull);
        chipsWait = findViewById(R.id.chipsWait);
        btnUndo = findViewById(R.id.btnUndo);
        openSwitch = findViewById(R.id.switchOpen);
        countsSwitch = findViewById(R.id.switchCounts);

        // Quick buttons
        btnFree.setOnClickListener(v -> tap(() -> place.setLevel(Place.Level.FREE)));
        btnBusy.setOnClickListener(v -> tap(() -> place.setLevel(Place.Level.BUSY)));
        btnFull.setOnClickListener(v -> tap(() -> place.setLevel(Place.Level.FULL)));

        // Optional exact counts
        findViewById(R.id.btnSeatsMinus).setOnClickListener(v -> tap(() -> place.changeSeatsTaken(-1)));
        findViewById(R.id.btnSeatsPlus).setOnClickListener(v -> tap(() -> place.changeSeatsTaken(+1)));
        findViewById(R.id.btnWaitingMinus).setOnClickListener(v -> tap(() -> place.changeWaiting(-1)));
        findViewById(R.id.btnWaitingPlus).setOnClickListener(v -> tap(() -> place.changeWaiting(+1)));

        // Wait time chips: "Not sure", 10 min, 20 min, ...
        LayoutInflater inflater = LayoutInflater.from(this);
        for (int minutes : WAIT_CHOICES) {
            Chip chip = (Chip) inflater.inflate(R.layout.chip_choice, chipsWait, false);
            chip.setId(View.generateViewId());
            chip.setTag(minutes);
            chip.setText(minutes == 0 ? getString(R.string.wait_choice_none)
                    : minutes == 60 ? getString(R.string.wait_choice_hour)
                    : getString(R.string.wait_choice_min, minutes));
            chipsWait.addView(chip);
        }
        chipsWait.setOnCheckedStateChangeListener((group, checkedIds) -> {
            if (updatingUi) return;
            if (checkedIds.isEmpty()) { // tapped the selected chip again: keep it selected
                show();
                return;
            }
            Chip chip = group.findViewById(checkedIds.get(0));
            int minutes = (Integer) chip.getTag();
            tap(() -> place.waitMinutes = minutes);
        });

        countsSwitch.setOnCheckedChangeListener((b, isChecked) -> {
            if (updatingUi) return;
            tap(() -> place.countSeats = isChecked);
        });

        openSwitch.setOnCheckedChangeListener((b, isChecked) -> {
            if (updatingUi) return;
            tap(() -> {
                if (isChecked) place.open = true;
                else place.close(); // closing time: clear everything
            });
        });

        btnUndo.setOnClickListener(v -> {
            if (beforeLastTap == null) return;
            place = beforeLastTap;
            beforeLastTap = null;
            store.save(place);
            show();
        });

        // Keep this screen underneath, so Back from Edit setup returns here.
        findViewById(R.id.btnEditSetup).setOnClickListener(v ->
                startActivity(new Intent(this, SetupActivity.class)));
    }

    @Override
    protected void onResume() {
        super.onResume();
        if (place != null) reload(); // setup may have changed
    }

    private void reload() {
        Place fresh = store.get(place.id);
        if (fresh != null) place = fresh;
        show();
    }

    /** Runs one button action, remembers the old state for Undo, and saves. */
    private void tap(Runnable action) {
        reload();
        beforeLastTap = place.copy();
        action.run();
        place.updatedAtMillis = System.currentTimeMillis();
        store.save(place);
        show();
    }

    private void show() {
        if (getSupportActionBar() != null) getSupportActionBar().setTitle(place.name);
        Place.Status s = place.status();
        textStatus.setText(StatusUi.label(s));
        textStatus.setTextColor(ContextCompat.getColor(this, StatusUi.color(s)));

        boolean open = place.open;
        sectionQuick.setVisibility(open && !place.countSeats ? View.VISIBLE : View.GONE);
        sectionCounts.setVisibility(open && place.countSeats ? View.VISIBLE : View.GONE);
        sectionWait.setVisibility(open && !place.canSitNow() ? View.VISIBLE : View.GONE);
        countsSwitch.setVisibility(open ? View.VISIBLE : View.GONE);

        // The chosen quick button stays bright, the others fade.
        btnFree.setAlpha(place.level == Place.Level.FREE ? 1f : 0.35f);
        btnBusy.setAlpha(place.level == Place.Level.BUSY ? 1f : 0.35f);
        btnFull.setAlpha(place.level == Place.Level.FULL ? 1f : 0.35f);

        textSeats.setText(place.seatsTaken + " / " + place.seats);
        textSeatsOpen.setText(place.seatsOpen() == 0
                ? getString(R.string.staff_all_taken)
                : getString(R.string.staff_seats_open,
                        StatusUi.count(this, R.plurals.n_seats, place.seatsOpen())));
        textWaiting.setText(String.valueOf(place.waiting));

        btnUndo.setEnabled(beforeLastTap != null);
        updatingUi = true;
        openSwitch.setChecked(place.open);
        countsSwitch.setChecked(place.countSeats);
        for (int i = 0; i < chipsWait.getChildCount(); i++) {
            Chip chip = (Chip) chipsWait.getChildAt(i);
            chip.setChecked((Integer) chip.getTag() == place.waitMinutes);
        }
        updatingUi = false;
    }

    @Override
    public boolean onSupportNavigateUp() {
        finish();
        return true;
    }
}
