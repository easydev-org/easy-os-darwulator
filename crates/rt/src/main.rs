//! rt — base-linux runner: loads a Mach-O image with the loader and runs it
//! against the Rust libSystem symbol table. (The easyos supervisor backend
//! will implement the same entry points via SET_UNIX_SUP / SUP_*.)

use std::collections::HashMap;

pub fn run_macho(file: &[u8]) -> Result<i64, String> {
    let mut syms: HashMap<String, u64> = HashMap::new();
    darwulator_objc::objc_init();
    for (name, addr) in darwulator_libsystem::symbol_table() {
        syms.insert(name.to_string(), addr as u64);
    }
    for (name, addr) in darwulator_objc::symbol_table() {
        syms.insert(name.to_string(), addr as u64);
    }
    let img = darwulator_loader::load_in_process(file, &darwulator_loader::resolver(&syms))?;
    eprintln!(
        "[darwulator] loaded image base={:#x} entry={:#x} segments={} dylibs={:?}",
        img.macho.base,
        img.macho.entry.unwrap_or(0),
        img.macho.segments.len(),
        img.macho.dylibs
    );
    Ok(darwulator_loader::run_in_process(&img))
}

fn main() {
    let args: Vec<String> = std::env::args().collect();
    if args.len() < 2 {
        eprintln!("usage: darwulator-run <macho>");
        std::process::exit(2);
    }
    let data = match std::fs::read(&args[1]) {
        Ok(d) => d,
        Err(e) => { eprintln!("read {}: {e}", args[1]); std::process::exit(1); }
    };
    match run_macho(&data) {
        Ok(rc) => std::process::exit(rc as i32),
        Err(e) => { eprintln!("[darwulator] error: {e}"); std::process::exit(1); }
    }
}
