import BihLaw.Findings.Bih3756

/-!
# BIH-4051: the rulebook on the fund for special operations is an official secret (RS Zakon o suzbijanju korupcije čl. 17 st. 2) vs general acts of state bodies are published before they enter into force (Ustav Republike Srpske čl. 109 st. 2)

Formalized in MH-3546.

**The law** (39/16, 91/17): čl. 17 st. 1: the Special Department has a cash fund for special operations, 'чије се коришћење уређује посебним правилником који доноси главни републички јавни тужилац, на приједлог специјалног тужиоца'. St. 2: 'Правилник из
става 1. овог члана представља службену тајну.' Čl. 31 tač. 3 orders the chief prosecutor to issue it within 90 days. So the rulebook is to exist and to govern the use of the fund, and its text is to stay secret. Giving out or publishing an official secret
without authority is an offence (RS Krivični zakonik čl. 323).

**The Constitution**, čl. 109 st. 2: 'Prije stupanja na snagu, zakoni, drugi propisi i opšti akti državnih organa objavljuju se u odgovarajućem službenom glasilu.' The exception in st. 1 ('osim ako iz naročito opravdanih razloga') concerns the eight days
between publication and entry into force, not publication. Čl. 128 st. 1: 'Javno tužilaštvo je samostalan državni organ'.

**An open term**: 'opšti akti državnih organa'. The rulebook has rules for an unlimited number of cases and rests on a law, which speaks for it; it binds only the staff who use the fund, which speaks against it. Neither text defines the words.
`no_collision_if_no_general_act` is the control.

**Reading of 'objavljuju se'**: the acts themselves are published, so their text. If a notice that the rulebook was adopted were enough, both could be kept (`no_collision_if_notice_is_enough`).
-/

namespace BihLaw.Findings.Bih4051

open Bih3756 (unsettled prevails)

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o suzbijanju korupcije, organizovanog i najtežih oblika privrednog kriminala",
    gazette := "Službeni glasnik Republike Srpske 39/16, 91/17", article }

def constSource (article : String) : Source :=
  { Bih3756.ustavSource article with
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11" }

/-- An act that the chief public prosecutor of the Republic is to issue. -/
structure Act where
  /-- it is the special rulebook on the use of the cash fund for special operations (čl. 17 st. 1) -/
  fundRulebook : Bool
  /-- its author is a state body (Constitution čl. 109 st. 2, 128 st. 1) -/
  ofStateBody : Bool
  deriving Repr

/-- What is made public in the official gazette. -/
inductive Publication where
  | nothing
  /-- the title and the fact of adoption -/
  | notice
  | text
  deriving Repr, DecidableEq

/-- How the chief prosecutor deals with the act. -/
structure Conduct where
  /-- the act is issued and put into force -/
  inForce : Bool
  /-- what was published before that -/
  published : Publication
  deriving Repr

inductive Reading where
  | fullText
  | noticeEnough
  deriving Repr, DecidableEq

def Reading.meets : Reading → Publication → Prop
  | .fullText, p => p = .text
  | .noticeEnough, p => p ≠ .nothing

/-- 'opšti akti državnih organa' (Constitution čl. 109 st. 2). -/
def generalAct : OpenTerm Act :=
  { term := "opšti akti državnih organa", source := constSource "čl. 109 st. 2"
    decidedBy := "the Constitutional Court of Republika Srpska (Constitution čl. 115)"
    why := "neither the Constitution nor the law says whether a rulebook that binds only the staff of one department is a general act" }

/-- Čl. 17 st. 1 and 2 with čl. 31 tač. 3 (quoted above): the rulebook is issued and governs the fund, and its text is not made public. -/
def secretRulebook : Norm Act Conduct :=
  { source := lawSource "čl. 17 st. 2"
    scope := fun s => s.fundRulebook = true
    deontic := .duty fun _ c => c.inForce = true ∧ c.published ≠ .text }

/-- Constitution čl. 109 st. 2 (quoted above): a general act of a state body is in force only if it was published first. -/
def publishFirst (r : Reading) : Norm Act Conduct :=
  { source := constSource "čl. 109 st. 2"
    scope := fun s => s.ofStateBody = true ∧ generalAct.Holds s
    deontic := .duty fun _ c => c.inForce = true → r.meets c.published }

def witness : Act := ⟨true, true⟩

theorem law_applies : secretRulebook.applies witness := Norm.applies_of_no_exceptions rfl rfl

theorem const_applies (r : Reading) (h : generalAct.Holds witness) : (publishFirst r).applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, h⟩

/-- The witness in words: the chief public prosecutor issues the rulebook on the use of the fund, as čl. 17 and 31 order. It must govern the fund and its text must stay secret. If it is a general act of a state body, the Constitution lets it enter into
force only after its text was published. -/
theorem conflict (h : generalAct.Holds witness) : GenuineConflict secretRulebook (publishFirst .fullText) :=
  ⟨witness, ⟨law_applies, const_applies _ h, fun _ hc => hc.1.2 (hc.2 hc.1.1)⟩, unsettled rfl rfl id id⟩

theorem constitution_prevails (h : generalAct.Holds witness) : Prevails (publishFirst .fullText) secretRulebook witness :=
  prevails rfl rfl rfl id id (const_applies _ h) law_applies

/-! ## Controls -/

/-- If such a rulebook is no general act, the Constitution does not ask for its publication. -/
theorem no_collision_if_no_general_act (r : Reading) (s : Act) (h : ¬ generalAct.Holds s) : ¬ Collide secretRulebook (publishFirst r) s :=
  fun hc => h hc.2.1.1.2

/-- If a notice of its adoption is enough, the text can stay secret. -/
theorem no_collision_if_notice_is_enough (s : Act) : ¬ Collide secretRulebook (publishFirst .noticeEnough) s :=
  fun hc => hc.2.2 ⟨true, .notice⟩ ⟨⟨rfl, fun h => Publication.noConfusion h⟩, fun _ h => Publication.noConfusion h⟩

end BihLaw.Findings.Bih4051
