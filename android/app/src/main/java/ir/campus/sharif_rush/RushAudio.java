package ir.campus.sharif_rush;

import android.content.Context;
import android.content.SharedPreferences;
import android.media.AudioAttributes;
import android.media.AudioManager;
import android.media.SoundPool;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodChannel;

/** Small, locally generated PCM clips. No network, runtime plugins or permissions. */
public final class RushAudio {
    private final SoundPool pool;
    private final AudioManager manager;
    private final SharedPreferences prefs;
    private final MethodChannel channel;
    private final Map<String,Integer> ids = new HashMap<>();
    private final Set<Integer> ready = new HashSet<>();
    private int musicStream;
    private boolean running, closed, focus;
    private final AudioManager.OnAudioFocusChangeListener listener = change -> {
        if (closed) return;
        focus = change == AudioManager.AUDIOFOCUS_GAIN;
        if (!focus) stopAll();
        else syncMusic();
    };

    public RushAudio(Context context, BinaryMessenger messenger) {
        prefs = context.getSharedPreferences("rush_audio", Context.MODE_PRIVATE);
        manager = (AudioManager) context.getSystemService(Context.AUDIO_SERVICE);
        AudioAttributes attrs = new AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build();
        pool = new SoundPool.Builder().setMaxStreams(8).setAudioAttributes(attrs).build();
        pool.setOnLoadCompleteListener((p, id, status) -> {
            if (closed || status != 0) return;
            ready.add(id);
            syncMusic();
        });
        ids.put("loop",pool.load(context,R.raw.rush_loop,1));
        ids.put("coin",pool.load(context,R.raw.rush_coin,1));
        ids.put("hit",pool.load(context,R.raw.rush_hit,1));
        ids.put("power",pool.load(context,R.raw.rush_power,1));
        ids.put("end",pool.load(context,R.raw.rush_end,1));
        ids.put("goal",pool.load(context,R.raw.rush_goal,1));
        channel = new MethodChannel(messenger,"ir.campus.sharif_rush.audio");
        channel.setMethodCallHandler((call, result) -> {
            switch (call.method) {
                case "flags":
                    result.success((enabled("music") ? 1 : 0) | (enabled("effects") ? 2 : 0));
                    return;
                case "music":
                case "effects":
                    prefs.edit().putBoolean(call.method,Boolean.TRUE.equals(call.arguments)).apply();
                    if (!enabled("effects")) stopEffects();
                    syncFocus();
                    break;
                case "state":
                    String state = (String)call.arguments;
                    running = "run".equals(state);
                    if ("over".equals(state) && focus && enabled("effects")) {
                        stopAll();
                        play("end");
                        new android.os.Handler(android.os.Looper.getMainLooper()).postDelayed(() -> {
                            if (!closed && !running) syncFocus();
                        }, 900);
                    } else syncFocus();
                    break;
                case "play":
                    if (running && focus && enabled("effects")) play((String)call.arguments);
                    break;
                default: result.notImplemented(); return;
            }
            result.success(null);
        });
    }

    private boolean enabled(String name) { return prefs.getBoolean(name,true); }

    @SuppressWarnings("deprecation")
    private void syncFocus() {
        if (running && (enabled("music") || enabled("effects"))) {
            if (!focus && manager != null) {
                focus = manager.requestAudioFocus(listener,AudioManager.STREAM_MUSIC,
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_MAY_DUCK) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED;
            }
        } else {
            stopAll();
            if (manager != null) manager.abandonAudioFocus(listener);
            focus = false;
        }
        syncMusic();
    }

    private void syncMusic() {
        if (!running || !focus || !enabled("music")) {
            if (musicStream != 0) pool.stop(musicStream);
            musicStream = 0;
            return;
        }
        Integer id = ids.get("loop");
        if (musicStream == 0 && id != null && ready.contains(id))
            musicStream = pool.play(id, .33f, .33f, 10, -1, 1f);
    }

    private final int[] effects = new int[6];
    private int cursor;
    private void play(String name) {
        Integer id = ids.get(name);
        if (id == null || !ready.contains(id) || "loop".equals(name)) return;
        if (effects[cursor] != 0) pool.stop(effects[cursor]);
        effects[cursor] = pool.play(id,.8f,.8f,1,0,1f);
        cursor = (cursor+1) % effects.length;
    }
    private void stopEffects() {
        for (int i=0;i<effects.length;i++) {
            if (effects[i] != 0) pool.stop(effects[i]);
            effects[i] = 0;
        }
    }
    private void stopAll() {
        stopEffects();
        if (musicStream != 0) pool.stop(musicStream);
        musicStream = 0;
    }
    public void pause() {
        if (closed) return;
        running = false;
        syncFocus();
    }
    public void close() {
        if (closed) return;
        pause();
        closed = true;
        channel.setMethodCallHandler(null);
        pool.release();
    }
}
