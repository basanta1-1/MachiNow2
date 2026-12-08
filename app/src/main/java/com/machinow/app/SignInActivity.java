package com.machinow.app;

import android.content.Intent;
import android.os.Bundle;
import android.widget.EditText;

import androidx.appcompat.app.AppCompatActivity;

/**
 * Customer sign-in. For now it only asks a name and keeps it on this phone.
 * Real accounts (email, Google, LINE) need a server, which we haven't chosen yet.
 */
public class SignInActivity extends AppCompatActivity {

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        setContentView(R.layout.activity_sign_in);
        if (getSupportActionBar() != null) {
            getSupportActionBar().setTitle(R.string.sign_in_title);
            getSupportActionBar().setDisplayHomeAsUpEnabled(true);
        }
        EditText name = findViewById(R.id.editCustomerName);
        findViewById(R.id.btnSignIn).setOnClickListener(v -> {
            String n = name.getText().toString().trim();
            if (n.isEmpty()) {
                name.setError(getString(R.string.need_name));
                return;
            }
            new PlaceStore(this).setCustomerName(n);
            startActivity(new Intent(this, MainActivity.class));
            finish();
        });
    }

    @Override
    public boolean onSupportNavigateUp() {
        finish();
        return true;
    }
}
