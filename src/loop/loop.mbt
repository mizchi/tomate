// LoopDetector: detects consecutive same-movement executions

///|
pub(all) struct LoopDetector {
  max_consecutive : Int32
  action : @types.LoopAction
  mut last_movement : String?
  mut consecutive_count : Int32
}

///|
pub fn LoopDetector::new(config : @types.LoopDetectionConfig) -> LoopDetector {
  {
    max_consecutive: config.max_consecutive_same_step,
    action: config.action,
    last_movement: None,
    consecutive_count: 0,
  }
}

///|
pub fn LoopDetector::default() -> LoopDetector {
  {
    max_consecutive: 10,
    action: @types.LoopAction::Warn,
    last_movement: None,
    consecutive_count: 0,
  }
}

///|
#derive(Eq, Debug)
pub(all) enum LoopCheckResult {
  Ok
  Detected(Int32) // consecutive count
}

///|
pub fn LoopDetector::record(
  self : LoopDetector,
  movement_name : String,
) -> LoopCheckResult {
  match self.last_movement {
    Some(last) if last == movement_name => {
      self.consecutive_count += 1
      if self.consecutive_count >= self.max_consecutive {
        LoopCheckResult::Detected(self.consecutive_count)
      } else {
        LoopCheckResult::Ok
      }
    }
    _ => {
      self.last_movement = Some(movement_name)
      self.consecutive_count = 1
      LoopCheckResult::Ok
    }
  }
}

///|
pub fn LoopDetector::reset(self : LoopDetector) -> Unit {
  self.last_movement = None
  self.consecutive_count = 0
}

// CycleDetector: detects multi-step cyclic patterns (e.g., review→fix→review→fix)

///|
pub(all) struct CycleDetector {
  cycle_pattern : Array[String]
  threshold : Int32
  mut history : Array[String]
  mut cycle_count : Int32
}

///|
pub fn CycleDetector::new(
  cycle_pattern : Array[String],
  threshold : Int32,
) -> CycleDetector {
  { cycle_pattern, threshold, history: [], cycle_count: 0, }
}

///|
#derive(Eq, Debug)
pub(all) enum CycleCheckResult {
  Ok
  CycleDetected(Int32) // cycle count
}

///|
pub fn CycleDetector::record(
  self : CycleDetector,
  movement_name : String,
) -> CycleCheckResult {
  self.history.push(movement_name)
  let pattern_len = self.cycle_pattern.length()
  if pattern_len == 0 {
    return CycleCheckResult::Ok
  }
  // Check if the tail of history matches the cycle pattern
  let hist_len = self.history.length()
  if hist_len >= pattern_len {
    let mut matches = true
    for i in 0..<pattern_len {
      if self.history[hist_len - pattern_len + i] != self.cycle_pattern[i] {
        matches = false
        break
      }
    }
    if matches {
      self.cycle_count += 1
      if self.cycle_count >= self.threshold {
        return CycleCheckResult::CycleDetected(self.cycle_count)
      }
    }
  }
  CycleCheckResult::Ok
}

///|
pub fn CycleDetector::reset(self : CycleDetector) -> Unit {
  self.history = []
  self.cycle_count = 0
}

///|
pub fn CycleDetector::get_cycle_count(self : CycleDetector) -> Int32 {
  self.cycle_count
}

///|
pub impl Show for LoopCheckResult with fn output(self, logger) {
  logger.write_string(@debug.to_string(self))
}

///|
pub impl Show for CycleCheckResult with fn output(self, logger) {
  logger.write_string(@debug.to_string(self))
}
