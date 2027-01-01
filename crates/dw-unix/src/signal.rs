//! POSIX signal state shared by Unix-family lators (pending set, handlers).
use alloc::vec::Vec;

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Disposition { Default, Ignore, Handler(u64) }

pub struct SignalState {
    pending: u64,            // bit (sig-1) set while pending
    handlers: Vec<Disposition>, // indexed by signal number (1..=64)
}

impl SignalState {
    pub fn new() -> SignalState { SignalState { pending: 0, handlers: Vec::new() } }
    pub fn raise(&mut self, sig: u32) {
        if (1..=64).contains(&sig) { self.pending |= 1u64 << (sig - 1); }
    }
    pub fn is_pending(&self, sig: u32) -> bool {
        (1..=64).contains(&sig) && (self.pending & (1u64 << (sig - 1))) != 0
    }
    pub fn take_pending(&mut self) -> Option<u32> {
        if self.pending == 0 { return None; }
        let bit = self.pending.trailing_zeros();
        self.pending &= self.pending - 1;
        Some(bit + 1)
    }
    pub fn set_handler(&mut self, sig: u32, d: Disposition) {
        if (1..=64).contains(&sig) {
            let i = sig as usize;
            if self.handlers.len() <= i { self.handlers.resize(i + 1, Disposition::Default); }
            self.handlers[i] = d;
        }
    }
    pub fn handler(&self, sig: u32) -> Disposition {
        self.handlers.get(sig as usize).copied().unwrap_or(Disposition::Default)
    }
}
