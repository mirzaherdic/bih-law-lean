import BihLaw.Defects
import BihLaw.Temporal
import BihLaw.Findings.Bih0409

/-!
# BIH-1005: councils of the University of Zenica to adopt their rules of procedure within 30 days "od dana stupanja na snagu ovog zakona", a period that ended in 2005, before 6/09 wrote the duty

Zeničko-dobojski kanton, Zakon o Javnoj ustanovi Univerzitet u Zenici (Službene novine Zeničko-dobojskog kantona 1/18 – prečišćeni tekst,
10/18, 13/21, 12/26). Čl. 21b st. 5: "Rad vijeća biće uređen poslovnikom o radu kojeg donosi vijeće u roku od 30 dana od dana stupanja na
snagu ovog zakona." Čl. 21e st. 5 says the same of an institute's scientific council ("u roku do 30 dana od stupanja na snagu ovog
zakona"). The consolidated text does not mark where they come from. The amending law 6/09 (item 80; adopted 31 March 2009; read in the
gazette in MH-842 and again in MH-903) inserted both by its čl. 15: "Iza člana 21. dodaju se novi članovi …, koji glase: …". Its own final
articles (čl. 23, 24) set no other period for the rules.

**The reading.** Inside the act, "ovaj zakon" is the University law of 6/05, whose entry into force čl. 31 fixes: "Zakon stupa na snagu
osmog dana od dana objavljivanja". 6/05 appeared on 27 May 2005 (masthead), so the act was in force on 4 June 2005. Read so
(`Reading.act`, the reading of BIH-0409 and BIH-0518), the 30 days ended on 4 July 2005. 6/09 appeared on 27 April 2009 and entered into
force on the eighth day (its čl. 24), 5 May 2009. The other reading (`Reading.amendingLaw`) counts from that day, which is surely what was
meant; the duty is then meetable (`amendingLaw_meetable`). The finding rests on the first reading and says so.
-/

namespace BihLaw.Findings.Bih1005

open BihLaw
open BihLaw.Findings.Bih0409 (not_between Reading)

/-- 6/05: published 27 May 2005 (masthead), in force on the eighth day (now čl. 31). -/
def published05 : Date := ⟨2005, 5, 27⟩
def inForce05 : Date := published05.addDays 8
theorem inForce05_eq : inForce05 = ⟨2005, 6, 4⟩ := by decide +kernel

/-- 6/09: adopted 31 March 2009, published 27 April 2009 (masthead), in force on the eighth day (its čl. 24). -/
def adopted09 : Date := ⟨2009, 3, 31⟩
def published09 : Date := ⟨2009, 4, 27⟩
def inForce09 : Date := published09.addDays 8
theorem inForce09_eq : inForce09 = ⟨2009, 5, 5⟩ := by decide +kernel

def start : Reading → Date
  | .act => inForce05
  | .amendingLaw => inForce09

/-- The last of the 30 days, on each reading. -/
def deadline (r : Reading) : Date := (start r).addDays 30

theorem deadline_act : deadline .act = ⟨2005, 7, 4⟩ := by decide +kernel
theorem deadline_amendingLaw : deadline .amendingLaw = ⟨2009, 6, 4⟩ := by decide +kernel

/-- The body that owes its rules of procedure. -/
inductive Body where
  /-- the teaching council of a faculty or academy (čl. 21b st. 1) -/
  | teachingCouncil
  /-- the scientific council of an institute (čl. 21e st. 1) -/
  | scientificCouncil
  deriving DecidableEq

/-- A council of a unit of the University on a day. -/
structure Situation where
  body : Body
  /-- the day of the situation -/
  day : Date
  /-- the council already had rules of procedure, adopted before 6/09 was, that can serve for the council 6/09 regulates -/
  earlierRules : Bool

def article : Body → String
  | .teachingCouncil => "čl. 21b st. 5"
  | .scientificCouncil => "čl. 21e st. 5"

/-- čl. 21b st. 5 and čl. 21e st. 5 (quoted above).

Conditions encoded: the addressee is the council the article names, on a day the article governs (from 6/09's entry into force,
5 May 2009; the article did not exist before). No exception is written elsewhere.

Complying (conduct: the day the council adopts its rules): a council whose earlier rules serve needs nothing (counting it as complying only
helps compliance); otherwise the rules are adopted on a calendar day no later than the last of the 30 days, and not before the Assembly
adopted 6/09 (31 March 2009), which wrote the council's composition and competences that the rules carry out. -/
def adoptRules (b : Body) (r : Reading) : Norm Situation Date :=
  { source := { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o Javnoj ustanovi Univerzitet u Zenici",
                gazette := "Službene novine Zeničko-dobojskog kantona 1/18 – prečišćeni tekst, 10/18, 13/21, 12/26",
                article := article b }
    enacted := 20090505
    scope := fun s => s.body = b ∧ inForce09 ≤ s.day
    deontic := .duty fun s d => s.earlierRules = true ∨ (d.Valid ∧ d ≤ deadline r ∧ adopted09 ≤ d) }

/-- The witness: a council on 5 May 2009, when 6/09 enters into force, with no rules of procedure. -/
def witness (b : Body) : Situation := { body := b, day := ⟨2009, 5, 5⟩, earlierRules := false }

/-- Both duties are impossible for a council without rules on 5 May 2009: the rules would have to be adopted by 4 July 2005 and not
before 31 March 2009, and no day is both. -/
theorem defect_of (b : Body) : ImpossibleDuty (adoptRules b .act) := by
  refine (impossibleDuty_iff (n := adoptRules b .act) rfl).2
    ⟨witness b, Norm.applies_of_no_exceptions rfl ⟨rfl, by cases b <;> decide +kernel⟩, ?_⟩
  intro d h
  rcases h with h | ⟨_, h1, h2⟩
  · exact Bool.noConfusion h
  · exact not_between (a := deadline .act) (b := adopted09) (by decide +kernel) ⟨h1, h2⟩

/-- The finding: čl. 21b st. 5. The witness is the teaching council of a faculty in Zenica on 5 May 2009, with no rules of procedure. The
article governs it, and its time limit had passed almost four years earlier. -/
theorem defect : ImpossibleDuty (adoptRules .teachingCouncil .act) := defect_of .teachingCouncil

/-- The same for čl. 21e st. 5. -/
theorem defect_scientific : ImpossibleDuty (adoptRules .scientificCouncil .act) := defect_of .scientificCouncil

/-- Control: counted from 6/09's entry into force (to 4 June 2009), the duty can be met in every situation it governs. -/
theorem amendingLaw_meetable (b : Body) : ¬ ImpossibleDuty (adoptRules b .amendingLaw) :=
  not_impossibleDuty_of_meetable (n := adoptRules b .amendingLaw) rfl
    fun _ _ => ⟨⟨2009, 5, 20⟩, Or.inr ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩⟩

end BihLaw.Findings.Bih1005
