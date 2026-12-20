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
    print("E2E OK");
}
