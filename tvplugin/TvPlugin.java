// TipTop - TvPlugin.java - signed: Claude Sonnet 5.5 2026-11-30
package com.tiptop.toddler;

import android.app.Activity;
import android.graphics.Color;
import android.view.ViewGroup;
import android.webkit.JavascriptInterface;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;

import androidx.annotation.NonNull;

import org.godotengine.godot.Godot;
import org.godotengine.godot.plugin.GodotPlugin;
import org.godotengine.godot.plugin.UsedByGodot;

public class TvPlugin extends GodotPlugin {
    private WebView web;
    private volatile boolean open = false;

    public TvPlugin(Godot godot) {
        super(godot);
    }

    @NonNull
    @Override
    public String getPluginName() {
        return "TipTopTV";
    }

    private static final String ORIGIN = "https://com.tiptop.toddler";

    private static String page(String id) {
        return "<html><head><meta name='viewport' content='width=device-width,initial-scale=1'>"
            + "<style>html,body{margin:0;height:100%;background:#000;overflow:hidden;color:#fff;font:28px sans-serif}#p,iframe{width:100%;height:100%;border:0}#m{position:absolute;top:40%;width:100%;text-align:center}</style></head>"
            + "<body><div id='p'></div><div id='m'></div><script src='https://www.youtube.com/iframe_api'></script><script>"
            + "var pl;function onYouTubeIframeAPIReady(){pl=new YT.Player('p',{width:'100%',height:'100%',videoId:'" + id + "',"
            + "playerVars:{autoplay:1,controls:1,rel:0,playsinline:1,modestbranding:1,fs:0,iv_load_policy:3,origin:'" + ORIGIN + "'},"
            + "events:{onReady:function(e){e.target.playVideo();},"
            + "onStateChange:function(e){if(e.data===0){A.ended();}},"
            + "onError:function(e){document.getElementById('m').textContent='Error '+e.data;setTimeout(function(){A.failed();},4000);}}});}"
            + "setTimeout(function(){if(!pl){document.getElementById('m').textContent='No connection';setTimeout(function(){A.failed();},4000);}},15000);"
            + "</script></body></html>";
    }

    private class Bridge {
        @JavascriptInterface
        public void ended() {
            close();
        }

        @JavascriptInterface
        public void failed() {
            close();
        }
    }

    @UsedByGodot
    public void open(final String id, final int x, final int y, final int w, final int h) {
        final Activity act = getActivity();
        if (act == null) {
            return;
        }
        open = true;
        act.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (web != null) {
                    return;
                }
                web = new WebView(act);
                web.setBackgroundColor(Color.BLACK);
                WebSettings s = web.getSettings();
                s.setJavaScriptEnabled(true);
                s.setDomStorageEnabled(true);
                s.setMediaPlaybackRequiresUserGesture(false);
                web.setWebChromeClient(new WebChromeClient());
                web.setWebViewClient(new WebViewClient() {
                    @Override
                    public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
                        return r.isForMainFrame();
                    }
                });
                web.addJavascriptInterface(new Bridge(), "A");
                FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(w, h);
                lp.leftMargin = x;
                lp.topMargin = y;
                act.addContentView(web, lp);
                web.loadDataWithBaseURL(ORIGIN, page(id), "text/html", "utf-8", null);
            }
        });
    }

    @UsedByGodot
    public void close() {
        open = false;
        final Activity act = getActivity();
        if (act == null) {
            return;
        }
        act.runOnUiThread(new Runnable() {
            @Override
            public void run() {
                if (web != null) {
                    web.evaluateJavascript("try{pl.stopVideo();pl.destroy();}catch(e){}", null);
                    web.onPause();
                    web.pauseTimers();
                    web.loadUrl("about:blank");
                    ViewGroup p = (ViewGroup) web.getParent();
                    if (p != null) {
                        p.removeView(web);
                    }
                    web.destroy();
                    web = null;
                }
            }
        });
    }

    @UsedByGodot
    public boolean isOpen() {
        return open;
    }

    @Override
    public void onMainPause() {
        close();
    }

    @Override
    public void onMainDestroy() {
        close();
    }
}
