use std::fs;
use std::sync::{LazyLock, LockResult, Mutex};
use zip::read;
use zip::read::{read_zipfile_from_stream, ZipFile};
use fs::read;
use std::borrow::Cow;
use std::collections::HashMap;
use std::fs::{File, OpenOptions};
use std::hash::Hash;
use std::io::{Read, Write};
use std::iter::Zip;
use std::path::PathBuf;
use std::ptr::hash;
use extendr_api::throw_r_error;
use serde::{Deserialize, Serialize};
use zip::result::ZipResult;
use zip::ZipArchive;

#[derive(Deserialize)]
struct MessageXJson {
    messages: Vec<TextContent>,
}
#[derive(Serialize, Deserialize)]
struct TextContent {
    sender_name: String,
    content: Option<String>,
    timestamp_ms: u64
}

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

pub fn getdir() -> String {
    return std::env::current_dir().unwrap().into_os_string().into_string().unwrap()
}

pub fn preprocess_zipfiles() -> bool{
    let cachepath = std::env::current_dir().unwrap().join(".data").join("preprocessed");
    let _ = fs::create_dir_all(&cachepath);
    // let Ok(mut chat_hash_map) = CHAT_LIST.lock() else { return false };
    match PATH_LIST.lock() {
        Ok(list) => {
            for filepath in &*list {
                let Ok(opened_file) = File::open(filepath) else { continue };
                let Ok(mut archive) = ZipArchive::new(opened_file) else { continue };
                let mut messages_json: Vec<String> = Vec::new();

                for filename in archive.file_names(){
                    let namepath = filename.unwrap();
                    if !namepath.ends_with(".json") { continue; };
                    messages_json.push(namepath.to_string());
                }
                for messagefile_path in messages_json {
                    let Some(userkey) = messagefile_path.rsplit("/").nth(1) else { continue };
                    let Ok(mut userfile) = OpenOptions::new().create(true).append(true).open(cachepath.join(userkey.to_owned() + ".csv")) else { continue };
                    let Ok(zip_file) = archive.by_name(&messagefile_path) else { continue };
                    let _ = userfile.write_all(zipfile_handle(zip_file).as_bytes());
                    debug_log(messagefile_path + "was written into")
                }
            }
            return true
        }
        Err(_) => {
            return false
        }
    }
}
fn zipfile_handle(archivefile: ZipFile<File>) -> String{
    let mut output = String::new();
    let buffered_archive_file = std::io::BufReader::new(archivefile);
    let Ok(chatfile): Result<MessageXJson, _> = serde_json::from_reader(buffered_archive_file) else { return output };

    for message in chatfile.messages {
        let out = message.sender_name +
            "\x1F" +
            &message.content.unwrap().replace("\n", " ") +
            "\x1F" +
            &message.timestamp_ms.to_string() + "\n";
        output.push_str(&out);
    }

    return output;
}
fn fix_encoding(s: &str) -> String {
    let bytes: Vec<u8> = s.chars().map(|c| c as u8).collect();
    String::from_utf8_lossy(&bytes).into_owned()
}
pub fn wipe_all_data() -> bool {
    let cachepath = std::env::current_dir().unwrap().join(".data").join("preprocessed");
    match PATH_LIST.lock() {
        Ok(list) => {
            for path in &*list {
                let Ok(_) = fs::remove_file(path) else { return false };
            }
        }
        _ => {
            return false
        }
    }
    let Ok(_) = fs::remove_dir_all(cachepath) else { return false };
    return true
}

fn debug_log(what: String) {
    let Ok(mut debugfile) = OpenOptions::new().create(true).append(true).open("debug.txt") else {
        return;
    };
    let _ = debugfile.write_all((what + "\n").as_bytes());
}


