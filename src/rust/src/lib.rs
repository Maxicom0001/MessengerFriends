pub mod core;

use std::fs;
use std::fs::File;
use std::io::BufRead;
use extendr_api::prelude::*;
use crate::core::zipfilesio::*;

/// @export
#[extendr]
fn add_filepath_string(filepath: String) -> bool{
    return add_filepath(filepath);
}

#[extendr]
fn getdirff() -> String{
    return getdir()
}
#[extendr]
fn preprocess() -> bool {
    return preprocess_zipfiles()
}
// Macro to generate exports.
// This ensures exported functions are registered with R.
// See corresponding C code in `entrypoint.c`.
extendr_module! {
    mod projekt_spd1;
    fn add_filepath_string;
    fn getdirff;
    fn preprocess;
}
