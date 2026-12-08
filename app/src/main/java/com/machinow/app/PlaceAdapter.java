package com.machinow.app;

import android.content.Context;
import android.view.LayoutInflater;
import android.view.View;
import android.view.ViewGroup;
import android.widget.TextView;

import androidx.annotation.NonNull;
import androidx.core.content.ContextCompat;
import androidx.recyclerview.widget.RecyclerView;

import java.util.ArrayList;
import java.util.List;

/** One card per restaurant in the customer list. */
public class PlaceAdapter extends RecyclerView.Adapter<PlaceAdapter.Holder> {

    public interface OnPlaceClick {
        void onClick(Place place);
    }

    private final List<Place> places = new ArrayList<>();
    private final OnPlaceClick listener;
    private double fromLat, fromLng;

    public PlaceAdapter(OnPlaceClick listener) {
        this.listener = listener;
    }

    public void setPlaces(List<Place> newPlaces, double fromLat, double fromLng) {
        this.fromLat = fromLat;
        this.fromLng = fromLng;
        places.clear();
        places.addAll(newPlaces);
        notifyDataSetChanged();
    }

    @NonNull
    @Override
    public Holder onCreateViewHolder(@NonNull ViewGroup parent, int viewType) {
        View v = LayoutInflater.from(parent.getContext()).inflate(R.layout.item_place, parent, false);
        return new Holder(v);
    }

    @Override
    public void onBindViewHolder(@NonNull Holder h, int position) {
        Place p = places.get(position);
        Context c = h.itemView.getContext();
        long now = System.currentTimeMillis();
        h.itemView.setOnClickListener(v -> listener.onClick(p));

        h.name.setText(p.name);
        double meters = p.distanceMetersFrom(fromLat, fromLng);
        h.distance.setText(c.getString(R.string.distance_walk,
                Place.formatDistance(meters), Place.walkMinutes(meters)));

        if (!p.managed) {
            h.meta.setText(c.getString(R.string.card_meta, p.cuisine, p.area));
            h.seats.setText(R.string.no_live_counts);
            h.wait.setVisibility(View.GONE);
            h.status.setText(R.string.no_live);
            h.status.getBackground().mutate().setTint(ContextCompat.getColor(c, R.color.status_closed));
            return;
        }

        h.meta.setText(c.getString(R.string.card_meta_live, p.cuisine, p.area,
                Place.formatAgo(p.updatedAtMillis, now)));
        Place.Status s = p.status();
        h.status.setText(StatusUi.label(s));
        h.status.getBackground().mutate().setTint(ContextCompat.getColor(c, StatusUi.color(s)));

        if (s == Place.Status.CLOSED) {
            h.seats.setText(R.string.closed_now);
            h.wait.setVisibility(View.GONE);
            return;
        }
        h.seats.setText(StatusUi.seatsText(c, p, false));
        // "Seats free" already says it: no need for "Wait: No wait" too.
        h.wait.setVisibility(p.canSitNow() ? View.GONE : View.VISIBLE);
        h.wait.setText(c.getString(R.string.card_wait, StatusUi.waitText(c, p)));
    }

    @Override
    public int getItemCount() {
        return places.size();
    }

    static class Holder extends RecyclerView.ViewHolder {
        final TextView name, meta, distance, seats, wait, status;

        Holder(View v) {
            super(v);
            name = v.findViewById(R.id.textName);
            meta = v.findViewById(R.id.textMeta);
            distance = v.findViewById(R.id.textDistance);
            seats = v.findViewById(R.id.textSeats);
            wait = v.findViewById(R.id.textWait);
            status = v.findViewById(R.id.textStatus);
        }
    }
}
