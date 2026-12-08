package com.machinow.app;

import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.location.Location;
import android.os.Bundle;
import android.text.Editable;
import android.text.TextWatcher;
import android.view.Menu;
import android.view.MenuItem;
import android.widget.EditText;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.appcompat.app.AppCompatActivity;
import androidx.core.app.ActivityCompat;
import androidx.recyclerview.widget.LinearLayoutManager;
import androidx.recyclerview.widget.RecyclerView;

import java.util.ArrayList;
import java.util.List;

/** Customer home: nearby restaurants, nearest first, with a search box (like a food delivery app). */
public class MainActivity extends AppCompatActivity {

    private static final int REQUEST_LOCATION = 1;

    private PlaceStore store;
    private PlaceAdapter adapter;
    private TextView textFrom;
    private String query = "";
    private double myLat = LocationHelper.DEFAULT_LAT, myLng = LocationHelper.DEFAULT_LNG;
    private boolean usingRealLocation = false;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_main);

        store = new PlaceStore(this);
        if (getSupportActionBar() != null) {
            getSupportActionBar().setTitle(getString(R.string.hello_name, store.getCustomerName()));
        }
        textFrom = findViewById(R.id.textFrom);

        RecyclerView list = findViewById(R.id.listPlaces);
        list.setLayoutManager(new LinearLayoutManager(this));
        adapter = new PlaceAdapter(place -> {
            Intent i = new Intent(this, PlaceDetailActivity.class);
            i.putExtra(PlaceDetailActivity.EXTRA_PLACE_ID, place.id);
            i.putExtra(PlaceDetailActivity.EXTRA_FROM_LAT, myLat);
            i.putExtra(PlaceDetailActivity.EXTRA_FROM_LNG, myLng);
            startActivity(i);
        });
        list.setAdapter(adapter);

        EditText search = findViewById(R.id.editSearch);
        search.addTextChangedListener(new TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int a, int b, int c) { }
            @Override public void onTextChanged(CharSequence s, int a, int b, int c) { }
            @Override public void afterTextChanged(Editable s) {
                query = s.toString();
                refresh();
            }
        });

        // Ask only on first open, not again after the screen rotates.
        if (savedInstanceState == null) askForLocation();
        else if (LocationHelper.hasPermission(this)) loadLastLocation();
    }

    @Override
    protected void onResume() {
        super.onResume();
        refresh();
    }

    private void refresh() {
        List<Place> shown = new ArrayList<>();
        for (Place p : store.getAll()) {
            if (p.matches(query)) shown.add(p);
        }
        shown.sort((a, b) -> Double.compare(
                a.distanceMetersFrom(myLat, myLng), b.distanceMetersFrom(myLat, myLng)));
        adapter.setPlaces(shown, myLat, myLng);
        textFrom.setText(usingRealLocation ? R.string.from_my_location : R.string.from_default);
    }

    // ---- Location: Android's own free LocationManager, no Google Maps account needed ----

    private void askForLocation() {
        if (LocationHelper.hasPermission(this)) {
            loadLastLocation();
        } else {
            ActivityCompat.requestPermissions(this,
                    new String[]{Manifest.permission.ACCESS_COARSE_LOCATION}, REQUEST_LOCATION);
        }
    }

    @Override
    public void onRequestPermissionsResult(int requestCode, @NonNull String[] permissions,
                                           @NonNull int[] grantResults) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults);
        if (requestCode == REQUEST_LOCATION && grantResults.length > 0
                && grantResults[0] == PackageManager.PERMISSION_GRANTED) {
            loadLastLocation();
        }
    }

    private void loadLastLocation() {
        Location best = LocationHelper.lastKnown(this);
        if (best != null) {
            myLat = best.getLatitude();
            myLng = best.getLongitude();
            usingRealLocation = true;
            refresh();
        }
    }

    @Override
    public boolean onCreateOptionsMenu(Menu menu) {
        getMenuInflater().inflate(R.menu.main_menu, menu);
        return true;
    }

    @Override
    public boolean onOptionsItemSelected(MenuItem item) {
        if (item.getItemId() == R.id.action_sign_out) {
            store.setCustomerName(null);
            finish(); // back to the start screen
            return true;
        }
        if (item.getItemId() == R.id.action_reset) {
            store.reset();
            refresh();
            return true;
        }
        return super.onOptionsItemSelected(item);
    }
}
