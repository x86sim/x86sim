//! Bar items, navigation items and view controllers
use super::{gen_refuse, G, R};
use crate::dev::xmltree::El;

/// A <tabBarItem> or <barButtonItem>
pub fn bar_item<'a>(g: &mut G<'a>, el: &'a El) -> R<usize> {
    g.take(el);
    g.a(el, "key");
    let tab = el.tag == "tabBarItem";
    let base = if tab { "UITabBarItem" } else { "UIBarButtonItem" };
    let swap = g.class_of(el, base);
    let o = g.obj(if swap.is_some() { "UIClassSwapper" } else { base });
    if let Some(id) = el.get("id") {
        g.ids.insert(id.into(), o);
    }
    if !tab {
        g.bar_items.push(o);
    }
    if !g.no(el, "enabled") {
        g.flag(o, "UIEnabled", true);
    }
    if let Some(t) = g.a(el, "title") {
        let s = g.text(t, &format!("{}.title", el.get("id").unwrap_or("")));
        g.r(o, "UITitle", s);
    }
    if let Some(i) = g.image_attr(el, "image") {
        g.r(o, "UIImage", i);
    }
    if let Some(i) = g.image_attr(el, "selectedImage") {
        g.r(o, "UISelectedImage", i);
    }
    if let Some(t) = g.int(el, "tag")? {
        g.i(o, "UITag", t);
    }
    if !tab {
        if let Some(si) = g.a(el, "systemItem") {
            let Some(n) = SYSTEM_ITEMS.iter().position(|s| *s == si) else { gen_refuse!("{}: systemItem {si:?} isn't something x86Sim's ibtool compiles yet", g.path) };
            g.flag(o, "UIIsSystemItem", true);
            g.i(o, "UISystemItem", n as i64);
        }
        // (no style: Interface Builder's default, bordered; an explicit plain one is UIKit's default, not archived)
        let st = match g.a(el, "style") {
            Some("done") => 2,
            None => 1,
            Some("plain") => 0,
            Some(v) => gen_refuse!("{}: barButtonItem style {v:?} isn't something x86Sim's ibtool compiles yet", g.path),
        };
        if st != 0 {
            g.i(o, "UIStyle", st);
        }
        if let Some(c) = g.color_key(el, "tintColor")? {
            g.r(o, "UITintColor", c);
        }
    } else if let Some(si) = g.a(el, "systemItem") {
        let Some(n) = TAB_SYSTEM_ITEMS.iter().position(|s| *s == si) else { gen_refuse!("{}: tab systemItem {si:?} isn't something x86Sim's ibtool compiles yet", g.path) };
        g.i(o, "UISystemItem", n as i64);
    }
    if let Some(c) = swap {
        g.s(o, "UIClassName", &c);
        g.s(o, "UIOriginalClassName", base);
    }
    g.connections(el, o);
    Ok(o)
}

const SYSTEM_ITEMS: [&str; 25] = [
    "done", "cancel", "edit", "save", "add", "flexibleSpace", "fixedSpace", "compose", "reply", "action", "organize", "bookmarks", "search", "refresh", "stop", "camera", "trash", "play", "pause", "rewind",
    "fastForward", "undo", "redo", "pageCurl", "close",
];
const TAB_SYSTEM_ITEMS: [&str; 12] = ["more", "favorites", "featured", "topRated", "recents", "contacts", "history", "bookmarks", "search", "downloads", "mostRecent", "mostViewed"];
