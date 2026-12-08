package com.machinow.app;

import android.content.Intent;
import android.os.Bundle;

import androidx.appcompat.app.AppCompatActivity;

/** First screen: choose "For customers" or "For restaurants". */
public class StartActivity extends AppCompatActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_start);
        PlaceStore store = new PlaceStore(this);

        findViewById(R.id.btnCustomer).setOnClickListener(v -> {
            boolean signedIn = store.getCustomerName() != null;
            startActivity(new Intent(this, signedIn ? MainActivity.class : SignInActivity.class));
        });

        findViewById(R.id.btnRestaurant).setOnClickListener(v -> {
            boolean setUp = store.get(store.getMyShopId()) != null;
            startActivity(new Intent(this, setUp ? StaffActivity.class : SetupActivity.class));
        });
    }
}
