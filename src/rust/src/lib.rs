use std::fs;
use std::fs::File;
use std::io::BufRead;
use extendr_api::prelude::*;

/// Return string `"Hello world!"` to R.
/// @export
#[extendr]
fn hello_world() -> &'static str {
    "Hello world!"
}

/// @export
#[extendr]
fn add(a: i32, b: i32) -> i32 {
    return a + b
}

/// @export
#[extendr]
fn return_txt_contents(filepath: &str) -> String {
    let message = fs::read_to_string(filepath).unwrap();
    return message;
}

/// @export
#[extendr]
fn return_temp_filepath(filepath: &str) -> String {
    return filepath.to_string();
}

/// @export
#[extendr]
fn read_zipfiles(filepath: &str) {
    for zippath in filepath.split(", "){

    }
}
// Macro to generate exports.
// This ensures exported functions are registered with R.
// See corresponding C code in `entrypoint.c`.
extendr_module! {
    mod projekt_spd1;
    fn hello_world;
    fn add;
    fn return_txt_contents;
    fn return_temp_filepath;
    fn read_zipfiles;
}
