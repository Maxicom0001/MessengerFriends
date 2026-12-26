use std::fs;
use std::sync::{LockResult, Mutex};
use zip::read;
use zip::read::read_zipfile_from_stream;
use fs::read;
use std::fs::File;
use std::iter::Zip;
use zip::result::ZipResult;
use zip::ZipArchive;

static PATH_LIST: Mutex<Vec<String>> = Mutex::new(Vec::new());

pub fn add_filepath(filepath: String) -> bool{
    match PATH_LIST.lock() {
        Ok(mut list) => {
            list.push(filepath);
            return true
        }
        Err(_) => {
            return false
        }
    }
}

