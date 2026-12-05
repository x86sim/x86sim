//! Storyboards
use super::{gen_refuse, R};
use crate::dev::ib::Ctx;
use crate::dev::xmltree::El;

pub fn compile(_ctx: &Ctx, _doc: &El, path: &str, _dir: &str) -> R<String> {
    gen_refuse!("{path}: storyboards are not compiled by the general compiler yet")
}
