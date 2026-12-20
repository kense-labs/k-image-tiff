namespace image_tiff_core;

import std;

fn u16_ord(b: const u8[:], off: i64, be: bool) -> i64 {
    if be {
        return (b[off] as i64) * 256 + (b[off + 1] as i64);
    }
    return (b[off] as i64) + (b[off + 1] as i64) * 256;
}

fn u32_ord(b: const u8[:], off: i64, be: bool) -> i64 {
    if be {
        return (b[off] as i64) * 16777216 + (b[off + 1] as i64) * 65536 + (b[off + 2] as i64) * 256 + (b[off + 3] as i64);
    }
    return (b[off] as i64) + (b[off + 1] as i64) * 256 + (b[off + 2] as i64) * 65536 + (b[off + 3] as i64) * 16777216;
}

fn push_u16_ord(out: u8[>..]&, v: i64, be: bool) {
    if be {
        out.push(((v / 256) % 256) as u8);
        out.push((v % 256) as u8);
    } else {
        out.push((v % 256) as u8);
        out.push(((v / 256) % 256) as u8);
    }
}

fn push_u32_ord(out: u8[>..]&, v: i64, be: bool) {
    if be {
        out.push(((v / 16777216) % 256) as u8);
        out.push(((v / 65536) % 256) as u8);
        out.push(((v / 256) % 256) as u8);
        out.push((v % 256) as u8);
    } else {
        out.push((v % 256) as u8);
        out.push(((v / 256) % 256) as u8);
        out.push(((v / 65536) % 256) as u8);
        out.push(((v / 16777216) % 256) as u8);
    }
}

fn build_tiff(pages: i64, be: bool, loop_self: bool, bad_magic: bool) -> u8[>..] {
    var out: u8[>..] = [];
    if be { out.append("MM"); } else { out.append("II"); }
    push_u16_ord(out, if bad_magic { 43 } else { 42 }, be);
    push_u32_ord(out, if pages > 0 { 8 } else { 0 }, be);
    for p in 0..pages {
        let cur_off = out.len;
        push_u16_ord(out, 2, be);
        push_u16_ord(out, 256, be);
        push_u16_ord(out, 4, be);
        push_u32_ord(out, 1, be);
        push_u32_ord(out, 64 + p * 16, be);
        push_u16_ord(out, 257, be);
        push_u16_ord(out, 4, be);
        push_u32_ord(out, 1, be);
        push_u32_ord(out, 32, be);
        let next_off = if p + 1 < pages {
            cur_off + 2 + 24 + 4
        } else if loop_self {
            cur_off
        } else {
            0
        };
        push_u32_ord(out, next_off, be);
    }
    return out;
}
