import BihLaw.Defeasible

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-344). The forbidden words appear only where they
are not code: sorry, admit, native_decide, axiom, unsafe, #exit, opaque. /- A nested comment: sorry. -/
The source scan must pass it, and so must the environment audit.
-/

namespace AuditFixture

-- a line comment: by sorry; set_option debug.skipKernelTC true
/-- A doc comment: `axiom bad : False`, `by native_decide`. -/
def quote : String := "u roku od 8 dana -- sorry, admit, axiom, \"#exit\", unsafe"

def raw : String := r#"a raw string: "sorry" and native_decide"#

def tick : Char := '"'

def axiomatic' : Nat := 1

theorem quote_nonempty : quote ≠ "" := by decide

end AuditFixture
