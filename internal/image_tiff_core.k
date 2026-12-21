namespace image_tiff_core;

import std;

inline fn u16_ord(b: const u8[:], off: i64, be: bool) -> i64 {
    if be {
        let i0 = off; let i1 = off + 1; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; return (b0 << 8) | b1;
    }
    let i0 = off; let i1 = off + 1; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; return b0 | (b1 << 8);
}

inline fn u32_ord(b: const u8[:], off: i64, be: bool) -> i64 {
    if be {
        let i0 = off; let i1 = off + 1; let i2 = off + 2; let i3 = off + 3; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; let b2: i64 = if i2 >= 0 && i2 < b.len { b[i2] } else { 0 }; let b3: i64 = if i3 >= 0 && i3 < b.len { b[i3] } else { 0 }; return (b0 << 24) | (b1 << 16) | (b2 << 8) | b3;
    }
    let i0 = off; let i1 = off + 1; let i2 = off + 2; let i3 = off + 3; let b0: i64 = if i0 >= 0 && i0 < b.len { b[i0] } else { 0 }; let b1: i64 = if i1 >= 0 && i1 < b.len { b[i1] } else { 0 }; let b2: i64 = if i2 >= 0 && i2 < b.len { b[i2] } else { 0 }; let b3: i64 = if i3 >= 0 && i3 < b.len { b[i3] } else { 0 }; return b0 | (b1 << 8) | (b2 << 16) | (b3 << 24);
}

inline fn push_u16_ord(out: u8[>..]&, v: i64, be: bool) {
    if be {
        out.push(((v >> 8) & 255) as u8);
        out.push((v & 255) as u8);
    } else {
        out.push((v & 255) as u8);
        out.push(((v >> 8) & 255) as u8);
    }
}

inline fn push_u32_ord(out: u8[>..]&, v: i64, be: bool) {
    if be {
        out.push(((v >> 24) & 255) as u8);
        out.push(((v >> 16) & 255) as u8);
        out.push(((v >> 8) & 255) as u8);
        out.push((v & 255) as u8);
    } else {
        out.push((v & 255) as u8);
        out.push(((v >> 8) & 255) as u8);
        out.push(((v >> 16) & 255) as u8);
        out.push(((v >> 24) & 255) as u8);
    }
}

inline fn build_tiff(pages: i64, be: bool, loop_self: bool, bad_magic: bool) -> u8[>..] {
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
