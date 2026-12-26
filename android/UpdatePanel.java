package com.levymtmr.brasas;

import android.app.Activity;
import android.app.Dialog;
import android.content.res.ColorStateList;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.ColorDrawable;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.view.Gravity;
import android.view.View;
import android.view.Window;
import android.widget.*;

final class UpdatePanel extends Dialog {
    private static final int PAPER = 0xffffefd7, GOLD = 0xffedbc75, RUBY = 0xffd51b35;
    private final TextView message;
    private final Button close, accept;
    private final ProgressBar progress;

    private int dp(int value) {
        return Math.round(value * getContext().getResources().getDisplayMetrics().density);
    }

    private GradientDrawable plate(int fill, int edge) {
        GradientDrawable bg = new GradientDrawable();
        bg.setColor(fill);
        bg.setStroke(dp(1), edge);
        bg.setCornerRadius(dp(3));
        return bg;
    }

    private TextView label(String text, int size, int color) {
        TextView v = new TextView(getContext());
        v.setText(text);
        v.setTextColor(color);
        v.setTextSize(size);
        v.setTypeface(Typeface.create("sans-serif-medium", Typeface.NORMAL));
        return v;
    }

    private Button button(String text, boolean primary) {
        Button b = new Button(getContext());
        StateListDrawable skin = new StateListDrawable();
        skin.addState(new int[]{android.R.attr.state_pressed}, plate(0xff771322, PAPER));
        skin.addState(new int[]{android.R.attr.state_focused}, plate(RUBY, GOLD));
        skin.addState(new int[]{}, primary ? plate(0xffa3152b, RUBY) : plate(0xff2b1b18, 0xff936447));
        b.setBackgroundTintList(null);
        b.setBackground(skin);
        b.setText(text);
        b.setTextSize(14);
        b.setTextColor(PAPER);
        b.setAllCaps(false);
        b.setMinHeight(dp(48));
        b.setPadding(dp(12),0,dp(12),0);
        b.setFocusable(true);
        return b;
    }

    UpdatePanel(Activity activity) {
        super(activity, android.R.style.Theme_Material_Dialog_NoActionBar);
        Window window = getWindow();
        window.setBackgroundDrawable(new ColorDrawable(Color.TRANSPARENT));
        window.setDimAmount(0.78f);
        setCanceledOnTouchOutside(false);
        LinearLayout card = new LinearLayout(getContext());
        card.setOrientation(LinearLayout.VERTICAL);
        card.setPadding(dp(22),dp(15),dp(22),dp(16));
        card.setBackground(plate(0xff190f10,0xffac764b));
        TextView title = label("TATICAL   NINJAS", 19, PAPER);
        title.setTypeface(Typeface.create("sans-serif-black", Typeface.ITALIC));
        title.setLetterSpacing(0.07f);
        card.addView(title);
        TextView section = label("ATUALIZAÇÕES",12,GOLD);
        section.setLetterSpacing(0.18f);
        section.setPadding(0,0,0,dp(9));
        card.addView(section);
        View line = new View(getContext());
        line.setBackgroundColor(RUBY);
        card.addView(line,-1,dp(2));
        ScrollView scroll = new ScrollView(getContext());
        message = label("",16,PAPER);
        message.setPadding(0,dp(12),0,dp(12));
        scroll.addView(message);
        card.addView(scroll,new LinearLayout.LayoutParams(-1,-2,1));
        progress = new ProgressBar(getContext(),null,android.R.attr.progressBarStyleHorizontal);
        progress.setMax(100);
        progress.setProgressTintList(ColorStateList.valueOf(RUBY));
        progress.setProgressBackgroundTintList(ColorStateList.valueOf(0xff573331));
        progress.setIndeterminateTintList(ColorStateList.valueOf(GOLD));
        card.addView(progress,-1,dp(12));
        LinearLayout buttons = new LinearLayout(getContext());
        buttons.setGravity(Gravity.END);
        buttons.setPadding(0,dp(10),0,0);
        close = button("Fechar",false);
        close.setOnClickListener(v -> dismiss());
        buttons.addView(close);
        accept = button("",true);
        accept.setVisibility(View.GONE);
        LinearLayout.LayoutParams params = new LinearLayout.LayoutParams(-2,-2);
        params.leftMargin = dp(12);
        buttons.addView(accept,params);
        card.addView(buttons);
        setContentView(card);
        int width = activity.getResources().getDisplayMetrics().widthPixels;
        window.setLayout(Math.min(dp(480),width-dp(40)),-2);
    }

    // -2 hides the bar, -1 indicates work without a known total.
    void render(String text, String actionLabel, Runnable action, int percent) {
        message.setText(text);
        progress.setVisibility(percent == -2 ? View.GONE : View.VISIBLE);
        progress.setIndeterminate(percent == -1);
        if (percent >= 0) progress.setProgress(percent,true);
        close.setText(percent == -2 ? "Fechar" : "Cancelar");
        accept.setVisibility(action == null ? View.GONE : View.VISIBLE);
        accept.setText(actionLabel);
        accept.setOnClickListener(action == null ? null : v -> {
            accept.setVisibility(View.GONE);
            action.run();
        });
        if (action != null) accept.requestFocus();
        else if (!close.hasFocus()) close.requestFocus();
    }
}
