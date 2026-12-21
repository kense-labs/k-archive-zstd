import std;
import archive_zstd from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    var k = 0;
    for size in 8 { for limit in 8 { for kind in [0, 1, 3] { for mismatch in [false, true] {
        var src = str("\x28\xb5\x2f\xfd\x20"); src.push((if mismatch { size + 1 } else { size }) as u8); src.push((size * 8 + kind * 2 + 1) as u8); src.append("\x00\x00");
        if kind == 1 { src.push(97); } else { src.append("abcdefgh"[0..size]); }
        var out = str("!"); var f: archive_zstd::Frame[>..] = []; var p = 0; let rc = archive_zstd::decompress_block(src, limit, 1, out, f, p);
        let valid = !mismatch && kind != 3 && size <= limit;
        let ok = if valid { out[1..] == (if kind == 1 { "aaaaaaaa"[0..size] } else { "abcdefgh"[0..size] }) && f.len == 1 && f[0].first == 1 && f[0].after == size + 1 && p == src.len } else { f.len == 0 && out.len == 1 && p <= src.len };
        law(k, valid, rc == 0, ok); k += 1;
    } } } }

    let compressed = "\x28\xb5\x2f\xfd\x04\x58\x5d\x00\x00\x20\x61\x62\x63\x64\x01\x00\x99\x29\x47\x04\xf8\xef\x77\xac";
    var want = str(""); for i in 40 { want.append("abcd"); }
    for i in compressed.len { for limit in 159..162 {
        var src = str(compressed); if i != 0 { src[i] ^= 1; }
        var buf = str(""); var entries: archive_zstd::Frame[>..] = []; var off = 0;
        let rc = archive_zstd::decompress_block(src, limit, 1, buf, entries, off);
        let valid = (i == 0 || i == 5) && limit >= 160;
        let ok = if valid { buf[..] == want[..] && entries.len == 1 && off == src.len } else { buf.len == 0 && entries.len == 0 && off <= src.len };
        law(k, valid, rc == 0, ok); k += 1;
    } }
    var zbuf = str("");
    let c_rc = archive_zstd::compress_raw("hello zstd!", true, zbuf);
    var zdec = str("");
    let d_rc = archive_zstd::decompress(zbuf, 64, zdec);
    law(k, true, c_rc == 0 && d_rc == 0 && archive_zstd::is_zstd(zbuf) && !archive_zstd::is_zstd("no"), zdec[..] == "hello zstd!");
}
