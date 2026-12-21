namespace image_tiff;

import std;
import .internal.image_tiff_core;

struct TiffSummary {
    ok:           bool = false,
    rc:           i64  = 0,
    big_endian:   bool = false,
    page_count:   i64  = 0,
    first_width:  i64  = 0,
    first_height: i64  = 0,
}

inline fn tiff_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_tiff_header"; }
    if rc == 2 { return "empty_ifd_offset"; }
    if rc == 3 { return "ifd_out_of_bounds"; }
    if rc == 4 { return "ifd_cycle_detected"; }
    return "unknown_error";
}

inline fn build_tiff_fixture(pages: i64, be: bool, loop_self: bool, bad_magic: bool) -> u8[>..] {
    return image_tiff_core::build_tiff(pages, be, loop_self, bad_magic);
}

inline fn read_pages(data: const u8[:]) -> TiffSummary {
    if data.len < 8 {
        return TiffSummary { ok: false, rc: 1, .. };
    }
    var be = false;
    if data[0] == 77 && data[1] == 77 {
        be = true;
    } else if data[0] == 73 && data[1] == 73 {
        be = false;
    } else {
        return TiffSummary { ok: false, rc: 1, .. };
    }
    if image_tiff_core::u16_ord(data, 2, be) != 42 {
        return TiffSummary { ok: false, rc: 1, .. };
    }
    var ifd_off = image_tiff_core::u32_ord(data, 4, be);
    if ifd_off == 0 {
        return TiffSummary { ok: false, rc: 2, .. };
    }
    var pages:   i64 = 0;
    var first_w: i64 = 0;
    var first_h: i64 = 0;
    while ifd_off != 0 {
        if ifd_off < 8 || ifd_off + 2 > data.len {
            return TiffSummary { ok: false, rc: 3, .. };
        }
        let entries = image_tiff_core::u16_ord(data, ifd_off, be);
        let next_pos = ifd_off + 2 + entries * 12;
        if next_pos + 4 > data.len {
            return TiffSummary { ok: false, rc: 3, .. };
        }
        if pages == 0 {
            for e in 0..entries {
                let eo = ifd_off + 2 + e * 12;
                let tag = image_tiff_core::u16_ord(data, eo, be);
                let val = image_tiff_core::u32_ord(data, eo + 8, be);
                if tag == 256 { first_w = val; }
                if tag == 257 { first_h = val; }
            }
        }
        pages += 1;
        let next_ifd = image_tiff_core::u32_ord(data, next_pos, be);
        if next_ifd != 0 && next_ifd <= ifd_off {
            return TiffSummary { ok: false, rc: 4, .. };
        }
        ifd_off = next_ifd;
        if pages > 64 {
            return TiffSummary { ok: false, rc: 4, .. };
        }
    }
    return TiffSummary {
        ok:           true,
        rc:           0,
        big_endian:   be,
        page_count:   pages,
        first_width:  first_w,
        first_height: first_h,
    };
}
