package com.machinow.app;

import android.content.Intent;
import android.location.Location;
import android.os.Bundle;
import android.view.LayoutInflater;
import android.widget.EditText;
import android.widget.TextView;
import android.widget.Toast;

import androidx.appcompat.app.AppCompatActivity;

import com.google.android.material.chip.Chip;
import com.google.android.material.chip.ChipGroup;

/**
 * Restaurant side, step 1: set up the restaurant once.
 * Name, cuisine, area, number of seats, and which hours are usually busy.
 * The restaurant is pinned where this phone is (set it up inside the restaurant).
 */
public class SetupActivity extends AppCompatActivity {

    private static final int FIRST_HOUR = 10;
    private static final int LAST_HOUR = 23;

    private PlaceStore store;
    private Place editing;
    private EditText editName, editCuisine, editArea, editSeats;
    private ChipGroup chipsHours;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_setup);
        if (getSupportActionBar() != null) {
            getSupportActionBar().setTitle(R.string.setup_title);
            getSupportActionBar().setDisplayHomeAsUpEnabled(true);
        }
        store = new PlaceStore(this);
        editing = store.get(store.getMyShopId());

        editName = findViewById(R.id.editName);
        editCuisine = findViewById(R.id.editCuisine);
        editArea = findViewById(R.id.editArea);
        editSeats = findViewById(R.id.editSeats);
        chipsHours = findViewById(R.id.chipsHours);

        // One tappable chip per hour, e.g. "12:00"
        LayoutInflater inflater = LayoutInflater.from(this);
        for (int h = FIRST_HOUR; h <= LAST_HOUR; h++) {
            Chip chip = (Chip) inflater.inflate(R.layout.chip_hour, chipsHours, false);
            chip.setText(h + ":00");
            chip.setTag(h);
            chipsHours.addView(chip);
        }

        if (editing != null) {
            editName.setText(editing.name);
            editCuisine.setText(editing.cuisine);
            editArea.setText(editing.area);
            editSeats.setText(String.valueOf(editing.seats));
            for (int i = 0; i < chipsHours.getChildCount(); i++) {
                Chip chip = (Chip) chipsHours.getChildAt(i);
                chip.setChecked(editing.busyHours.contains((Integer) chip.getTag()));
            }
        }

        findViewById(R.id.btnSaveSetup).setOnClickListener(v -> save());
    }

    private void save() {
        String name = editName.getText().toString().trim();
        if (name.isEmpty()) {
            editName.setError(getString(R.string.need_name));
            return;
        }
        int seats;
        try {
            seats = Integer.parseInt(editSeats.getText().toString().trim());
        } catch (NumberFormatException e) {
            seats = 0;
        }
        if (seats <= 0) {
            editSeats.setError(getString(R.string.need_number));
            return;
        }

        Place p = editing != null ? editing : new Place();
        if (editing == null) {
            p.id = PlaceStore.newId();
            p.managed = true;
            p.open = true;
            Location here = LocationHelper.lastKnown(this);
            p.lat = here != null ? here.getLatitude() : LocationHelper.DEFAULT_LAT;
            p.lng = here != null ? here.getLongitude() : LocationHelper.DEFAULT_LNG;
        }
        p.name = name;
        p.cuisine = editCuisine.getText().toString().trim();
        p.area = editArea.getText().toString().trim();
        p.seats = seats;
        if (p.seatsTaken > seats) p.seatsTaken = seats;
        p.busyHours.clear();
        for (int i = 0; i < chipsHours.getChildCount(); i++) {
            Chip chip = (Chip) chipsHours.getChildAt(i);
            if (chip.isChecked()) p.busyHours.add((Integer) chip.getTag());
        }
        p.updatedAtMillis = System.currentTimeMillis();
        store.save(p);
        store.setMyShopId(p.id);

        Toast.makeText(this, R.string.setup_saved, Toast.LENGTH_SHORT).show();
        // When editing, the live screen is still open underneath: just go back to it.
        if (editing == null) startActivity(new Intent(this, StaffActivity.class));
        finish();
    }

    @Override
    public boolean onSupportNavigateUp() {
        finish();
        return true;
    }
}
