//! Settings: the hub (appearance, open on start), the Apple Account, updates, limits, remote access (tunnels), this
//! computer (GPU helpers, disk use). The Apple ID and password go to this machine's own server only (core share/hub/account.rs):
//! the section shows only in this machine's browser.
use crate::api;
use crate::fmt;
use crate::hub;
use crate::poll::use_poll;
use crate::ui::*;
use dioxus::prelude::*;
use serde_json::{json, Value};

pub async fn save_hub(b: Value) {
    if let Err(e) = api::post("/api/hub/settings", b).await {
        toast_err(e);
    }
}

#[component]
pub fn Settings() -> Element {
    let h = hub();
    let data = use_poll::<Value>(|| Some("/api/hub/settings".into()), 2000);
    let save = move |b: Value| { spawn(async move { save_hub(b).await; data.reload(); }); };
    let upd = move |what: &'static str| { spawn(async move {
        if let Err(e) = api::post(&format!("/api/hub/update/{what}"), json!({})).await { toast_err(e) }
        data.reload();
    }); };
    let Some(v) = data.get() else { return rsx! { Page { PageHeader { title: "Settings" } Busy { text: "Reading…" } } } };
    let hs = &v["hub"];
    let u = &v["update"];
    // the Apple Account: this machine's browser, or the owner on their tailnet
    let account = h.hub.read().as_ref().is_some_and(|s| s.account || s.local);
    let sizes = v["sizes"].as_array().cloned().unwrap_or_default();
    let max = sizes.iter().filter_map(|s| s["bytes"].as_f64()).fold(1.0, f64::max);
    let free_gb = v["disk"]["free_gb"].as_f64().unwrap_or(0.0);
    let free = if free_gb >= 1000.0 { format!("{:.1} TB", free_gb / 1000.0) } else { format!("{} GB", free_gb.round()) };
    let gpu = v["gpu_helpers"].as_u64().unwrap_or(0);
    let phase = u["phase"].as_str().unwrap_or("").to_string();
    let tag = u["release"]["tag"].as_str().unwrap_or("").to_string();
    let version = u["version"].as_str().unwrap_or("").to_string();
    let supported = u["supported"] == true;
    let vline = match phase.as_str() {
        "checking" => "Checking…".to_string(),
        "up-to-date" => format!("{version} · Up to date"),
        "available" => format!("{tag} available"),
        "downloading" => format!("Downloading {tag}…"),
        "ready" => format!("{tag} ready · Restart to use"),
        _ => version.clone(),
    };
    let measuring = v["measuring"] == true;
    rsx! {
        Page {
            PageHeader { title: "Settings" }
            Section { title: "Hub",
                FormRow { label: "Appearance", tip: "System follows the desktop's light or dark setting",
                    Seg { items: seg_items(&[("system", "System"), ("dark", "Dark"), ("light", "Light")]), value: hs["appearance"].as_str().unwrap_or("system").to_string(), label: "Appearance", onchange: move |a: String| save(json!({"appearance": a})) }
                }
                FormRow { label: "Open a device when it starts", for_id: "set-open", Switch { id: "set-open", checked: hs["open_on_start"] == true, onchange: move |b: bool| save(json!({"open_on_start": b})) } }
            }
            if account { crate::pages::account::AccountSection {} } else {
                Section { title: "Apple Account", div { class: "px-4 py-3 text-sm text-zinc-600 dark:text-zinc-400", Tip { text: "Apple ID sign-in stays on the machine x86Sim runs on and your tailnet", "This machine's browser or your tailnet only" } } }
            }
            Section { title: "Updates",
                FormRow { label: "Check for updates", tip: if supported { "At start and every 6 hours" } else { "AppImage only" }, for_id: "set-upd",
                    if !supported { Badge { tone: "secondary", "AppImage only" } }
                    Switch { id: "set-upd", checked: hs["check_updates"] == true, disabled: !supported, onchange: move |b: bool| save(json!({"check_updates": b})) }
                }
                if supported {
                    FormRow { label: "Channel", tip: "Pre-release adds test builds, which may break things",
                        Seg { items: seg_items(&[("stable", "Stable"), ("pre", "Pre-release")]), value: u["channel"].as_str().unwrap_or("stable").to_string(), label: "Channel", onchange: move |c: String| save(json!({"channel": c})) }
                    }
                }
                FormRow { label: "Version",
                    span { class: "text-sm text-zinc-600 dark:text-zinc-400", role: "status", "{vline}" }
                    if supported {
                        if phase == "available" { Tip { text: "Replaces this AppImage; devices and data stay", button { class: "btn sm", r#type: "button", onclick: move |_| upd("download"), Icon { name: "download" } "Update to {tag}" } } }
                        else if phase == "ready" { Tip { text: "Restarts x86Sim; running devices keep running", button { class: "btn sm", r#type: "button", onclick: move |_| upd("restart"), Icon { name: "refresh-cw" } "Restart for {tag}" } } }
                        else { Tip { text: "Look for a newer release now", button { class: "btn outline sm", r#type: "button", "aria-label": "Check for updates now", disabled: phase == "checking" || phase == "downloading", onclick: move |_| upd("check"), Icon { name: "refresh-cw" } "Check now" } } }
                    }
                }
                if phase == "downloading" { div { class: "px-4 pb-3", Bar { value: u["progress"].as_f64(), label: "Downloading {tag}" } } }
                if let Some(e) = u["error"].as_str() { div { class: "px-4 pb-3", ErrorLine { text: e.to_string() } } }
            }
            crate::pages::limits::LimitsSection {}
            crate::pages::share::RemoteAccess {}
            Section { title: "This computer",
                FormRow { label: "GPU helpers", tip: "Metal on Vulkan (mtlvk); one may serve several devices",
                    span { class: "text-sm text-zinc-600 dark:text-zinc-400", if gpu > 0 { "{gpu} running" } else { "None running" } }
                }
                FormRow { label: "Disk use", tip: v["disk"]["path"].as_str().unwrap_or("").to_string(),
                    span { class: "text-sm tabular-nums text-zinc-600 dark:text-zinc-400", "{free} free" }
                    Tip { text: "Size of each cache and device",
                        button { class: "btn outline sm", r#type: "button", "aria-label": "Measure disk use", disabled: measuring, onclick: move |_| { spawn(async move { let _ = api::post("/api/hub/measure", json!({})).await; data.reload(); }); }, Icon { name: "hard-drive" } if measuring { "Measuring…" } else { "Measure" } }
                    }
                }
                if !sizes.is_empty() {
                    ul { class: "flex flex-col gap-2 px-4 py-3", "aria-label": "Disk use",
                        for s in sizes {
                            {
                                let b = s["bytes"].as_f64().unwrap_or(0.0);
                                let w = format!("{:.1}%", (b / max * 100.0).max(1.0));
                                rsx! {
                                    li { key: "{s[\"path\"].as_str().unwrap_or(\"\")}",
                                        Tip { text: s["path"].as_str().unwrap_or("").to_string(), class: "block",
                                            div { class: "grid grid-cols-[minmax(0,1fr)_auto] items-center gap-3 text-xs sm:grid-cols-[minmax(0,10rem)_6.5rem_1fr_4.5rem]",
                                                span { class: "truncate font-medium", "{s[\"name\"].as_str().unwrap_or(\"\")}" }
                                                span { class: "hidden truncate text-zinc-600 sm:block dark:text-zinc-400", "{s[\"what\"].as_str().unwrap_or(\"\")}" }
                                                span { class: "hidden h-1.5 rounded-full bg-zinc-100 sm:block dark:bg-zinc-800", "aria-hidden": "true", span { class: "block h-1.5 rounded-full bg-zinc-900 dark:bg-zinc-50", width: "{w}" } }
                                                span { class: "text-right tabular-nums text-zinc-600 dark:text-zinc-400", "{fmt::gb(b)}" }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
