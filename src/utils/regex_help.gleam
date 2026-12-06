import gleam/regexp

pub fn spaces_regex() -> regexp.Regexp {
  let assert Ok(r) = regexp.from_string("\\s+")
  r
}