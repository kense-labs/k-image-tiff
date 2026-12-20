import std;
import image_tiff from "..";

fn main() {
    let raw = image_tiff::build_tiff_fixture(3, true, false, false);
    let r = image_tiff::read_pages(raw[..]);
    assert(r.ok && r.rc == 0 && r.big_endian && r.page_count == 3 && r.first_width == 64 && r.first_height == 32);

    let cyc = image_tiff::build_tiff_fixture(2, false, true, false);
    let e = image_tiff::read_pages(cyc[..]);
    assert(!e.ok && e.rc == 4);
    assert(image_tiff::tiff_diagnostic(e.rc) == "ifd_cycle_detected");

    let le = image_tiff::build_tiff_fixture(1, false, false, false);
    let r2 = image_tiff::read_pages(le[..]);
    assert(r2.ok && !r2.big_endian && r2.page_count == 1);
    assert(image_tiff::tiff_diagnostic(0) == "ok");
    assert(image_tiff::tiff_diagnostic(1) == "invalid_tiff_header");
    assert(image_tiff::tiff_diagnostic(2) == "empty_ifd_offset");
    assert(image_tiff::tiff_diagnostic(3) == "ifd_out_of_bounds");
    assert(image_tiff::tiff_diagnostic(4) == "ifd_cycle_detected");
    assert(image_tiff::tiff_diagnostic(99) == "unknown_error");
    let cov_r_1 = image_tiff::read_pages("");
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    let cov_bm = image_tiff::build_tiff_fixture(1, true, false, true);
    let cov_e1 = image_tiff::read_pages(cov_bm[..]);
    assert(!cov_e1.ok && cov_e1.rc == 1);
    let cov_z = image_tiff::build_tiff_fixture(0, false, false, false);
    let cov_e2 = image_tiff::read_pages(cov_z[..]);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    var cov_lo = image_tiff::build_tiff_fixture(1, false, false, false);
    cov_lo[4] = 4;
    let cov_e3a = image_tiff::read_pages(cov_lo[..]);
    assert(!cov_e3a.ok && cov_e3a.rc == 3);
    let cov_tr = image_tiff::build_tiff_fixture(1, false, false, false);
    let cov_e3b = image_tiff::read_pages(cov_tr[0..12]);
    assert(!cov_e3b.ok && cov_e3b.rc == 3);
    let cov_many = image_tiff::build_tiff_fixture(65, false, false, false);
    let cov_e4 = image_tiff::read_pages(cov_many[..]);
    assert(!cov_e4.ok && cov_e4.rc == 4);
    print("E2E OK");
}
