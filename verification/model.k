import std;
import image_tiff from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for pages in 0..4 {
        for be_i in 0..2 {
            for cyc_i in 0..2 {
                for bad_m in 0..2 {
                    let be = be_i == 1;
                    let cyc = cyc_i == 1;
                    let bad = bad_m == 1;
                    let buf = image_tiff::build_tiff_fixture(pages, be, cyc, bad);
                    let res = image_tiff::read_pages(buf[..]);
                    let exp = !bad && pages > 0 && !cyc;
                    let post = if exp {
                        res.rc == 0 && res.page_count == pages && res.big_endian == be && res.first_width == 64
                    } else {
                        res.rc > 0 && res.page_count == 0
                    };
                    law(idx, exp, res.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
