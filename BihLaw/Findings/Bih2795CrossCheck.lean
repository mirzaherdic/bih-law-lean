import BihLaw.Defeasible

/-!
# BIH-2795, cross-check (MH-2721)

Second formalization, written without reading `BihLaw.Findings.Bih2795` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

**USK Zakon o javnom redu i miru** (Službeni glasnik Unsko-sanskog kantona 15/10 of 30. 9. 2010, in force on the eighth day, čl. 20).

* čl. 14 st. 2: "Privrednom društvu ili drugom pravnom licu, ili licu koje samostalno obavlja djelatnost, odgovornom licu ili licu kome je
  povjereno vođenje radnje, za prekršaj iz člana 7. stav (1) tačka 12, 16, 17, 19, 20. i 21. i člana 7. stav (2) ovog zakona može se izreći
  zaštitna mjera zabrane obavljanja djelatnosti u trajanju do šest mjeseci."
* čl. 14 st. 3: "Ako se prilikom izricanja kazni za prekršaje iz člana 7. stav (1) tačka 12, 16, 17, 19, 20. i 21. i člana 7. stav (2) utvrdi da
  su lica iz stava (2) ovog člana u toku posljednje dvije godine pravosnažno kažnjeni za neki od ovih prekršaja, tom licu će se obavezno
  izreći zaštitna mjera zabrane obavljanja djelatnosti u trajanju do šest mjeseci."
* čl. 6 tač. k: "'Imalac radnje' je fizičko lice koje samostalno obavlja djelatnost."

**FBiH Zakon o prekršajima** (ZP; 63/14, in force 14. 8. 2014, 19/25).

* čl. 32 st. 3: "Sud može okrivljenom fizičkom licu zabraniti vršenje poziva, djelatnosti ili dužnosti ako je počinilo prekršaj vršeći takav
  poziv, djelatnost ili dužnost i ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo
  rezultirati počinjenjem prekršaja u budućnosti. Zabrana … može se izreći u trajanju od tri mjeseca do jedne godine, …"
* čl. 32 st. 4: "Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti ili narediti zatvaranje poslovnih prostorija ili
  nametnuti druga ograničenja … u periodu do šest mjeseci koja se ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja."
* čl. 12 st. 2 keeps the cantons to the fines and measures of this law "i u granicama koje određuje ovaj zakon"; čl. 113 st. 2: "U slučaju da su
  drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon."

**Readings.**

* *'Će se obavezno izreći' is a command, 'može' a discretion* (so also ZP čl. 29 st. 1). The court that leaves the ban out does what the ZP
  allows, whatever it finds about new offences, and breaches the cantonal law. The earlier sentence is a fact the court may weigh (čl. 29
  st. 2); the ZP does not make it decide.
* *Is 'može' only the grant of a power, which another law may turn into a duty?* Then leaving the ban out would not be a right. For a legal
  person nothing would collide (`no_conflict_if_power_only`). For a natural person the finding of danger still stands as a condition: where the
  court does not find it, the ban the canton orders is one the ZP does not allow (`duty_conflict_without_danger`).
* *Two pairs*: the shop owner with čl. 32 st. 3 (`conflict`), the company with st. 4 (`conflict_legal_person`).
* *Responsible persons and persons entrusted with the shop.* The cantonal duty covers both. For the responsible person čl. 32 st. 2 leaves room
  ('Ako propisom kojim se određuje prekršaj nije drugačije određeno'), so no proof rests on one. The person entrusted with the shop is a natural
  person working there; the witness is the owner.
* *Minors*: ZP čl. 40 st. 1 does not list čl. 32, so st. 3 is read for adults.
* *Court decisions only.* A misdemeanour order is not modelled.
* *Priority.* Čl. 113 st. 2 names the norm to apply across two legal orders; it does not settle the pair (`docs/method/conflicts.md`). The cantonal law
  has no clause giving way.
-/

namespace BihLaw.Findings.Bih2795CrossCheck

open BihLaw

/-- The persons of čl. 14 st. 2, and everyone else. -/
inductive Offender where
  /-- 'privredno društvo ili drugo pravno lice' -/
  | legalPerson
  /-- 'lice koje samostalno obavlja djelatnost', the shop owner (čl. 6 tač. k) -/
  | selfEmployed
  /-- 'odgovorno lice' in a legal person -/
  | responsiblePerson
  /-- 'lice kome je povjereno vođenje radnje' -/
  | entrusted
  /-- any other natural person -/
  | otherNatural
  deriving DecidableEq, Repr

/-- The misdemeanour by provision of the cantonal law. -/
inductive Offence where
  /-- čl. 7 st. 1, by item -/
  | item (n : Nat)
  /-- čl. 7 st. 2: order not kept on one's own premises, or not reported -/
  | premises
  /-- any other misdemeanour -/
  | other
  deriving DecidableEq, Repr

/-- The misdemeanours of čl. 14 st. 2 and 3. -/
def Offence.listed : Offence → Bool
  | .item n => [12, 16, 17, 19, 20, 21].contains n
  | .premises => true
  | .other => false

/-- A court's decision on an accused found responsible. -/
structure Judgment where
  offender : Offender
  offence : Offence
  /-- a penalty is being imposed ('prilikom izricanja kazni') -/
  penaltyImposed : Bool
  /-- 'u toku posljednje dvije godine pravosnažno kažnjeni za neki od ovih prekršaja' -/
  finallyPunishedWithinTwoYears : Bool
  /-- at least 18; plays no part for a legal person -/
  adult : Bool
  /-- 'ako je počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost' -/
  inActivity : Bool
  deriving DecidableEq, Repr

/-- What the court does about the activity. -/
inductive Measure where
  | none
  | ban (days : Nat)
  /-- closing the premises or another restriction (ZP čl. 32 st. 4) -/
  | otherRestriction (days : Nat)
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

def danger : OpenTerm Judgment :=
  { term := "ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := zp "čl. 32 st. 3"
    decidedBy := "the court"
    why := "a forecast about the accused, made in each case" }

def appropriate : OpenTerm Judgment :=
  { term := "koja se ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja"
    source := zp "čl. 32 st. 4"
    decidedBy := "the court"
    why := "what is fit to prevent new offences is assessed in each case" }

/-- USK čl. 14 st. 3: one of the persons of st. 2, penalised for a listed misdemeanour, and finally punished for one of them within the
last two years. A ban of up to six months (180 days here; the length is not what collides) is obligatory. -/
def mustBan : Norm Judgment Measure :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o javnom redu i miru"
        gazette := "Službeni glasnik Unsko-sanskog kantona 15/10", article := "čl. 14 st. 3" }
    enacted := 20101008
    scope := fun j => j.offender ≠ .otherNatural ∧ j.offence.listed = true ∧ j.penaltyImposed = true ∧
      j.finallyPunishedWithinTwoYears = true
    deontic := .duty fun _ m => ∃ d, m = .ban d ∧ d ≤ 180 }

/-- ZP čl. 32 st. 3: an adult natural person other than the responsible person of st. 1 and 2, who committed the misdemeanour in the activity.
Allowed: no ban; on the finding of danger, a ban of three months to a year. -/
def mayBanNatural : Norm Judgment Measure :=
  { source := zp "čl. 32 st. 3; čl. 12 st. 2; čl. 113 st. 2"
    enacted := 20140814
    scope := fun j => j.offender ≠ .legalPerson ∧ j.offender ≠ .responsiblePerson ∧ j.adult = true ∧ j.inActivity = true
    deontic := .permission fun j m => m = .none ∨ (danger.Holds j ∧ ∃ d, m = .ban d ∧ 90 ≤ d ∧ d ≤ 365) }

/-- ZP čl. 32 st. 4: a legal person. Allowed: no measure; if it proves fit, a ban or another restriction of up to six months. -/
def mayBanLegal : Norm Judgment Measure :=
  { source := zp "čl. 32 st. 4; čl. 12 st. 2; čl. 113 st. 2"
    enacted := 20140814
    scope := fun j => j.offender = .legalPerson
    deontic := .permission fun j m =>
      m = .none ∨ (appropriate.Holds j ∧ ∃ d, (m = .ban d ∨ m = .otherRestriction d) ∧ d ≤ 180) }

/-- The owner of a bar who again let order be disturbed in it and did not report it, a year after a final fine for the same. -/
def owner : Judgment :=
  { offender := .selfEmployed, offence := .premises, penaltyImposed := true, finallyPunishedWithinTwoYears := true
    adult := true, inActivity := true }

/-- A company in the same position. -/
def company : Judgment := { owner with offender := .legalPerson }

/-- The owner: the ZP lets the court impose no ban, whatever it finds about new offences; the cantonal law orders the ban. -/
theorem conflict : GenuineConflict mayBanNatural mustBan :=
  ⟨owner,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
      .none, Or.inl rfl, fun ⟨_, h, _⟩ => Measure.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The company: the same against čl. 32 st. 4. -/
theorem conflict_legal_person : GenuineConflict mayBanLegal mustBan :=
  ⟨company,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
      .none, Or.inl rfl, fun ⟨_, h, _⟩ => Measure.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## The reading not taken: 'može' only gives the court a power -/

/-- Čl. 32 st. 3 read only as a limit: a ban needs the finding of danger and lasts three months to a year; leaving it out is not promised. -/
def limitNatural : Norm Judgment Measure :=
  { mayBanNatural with
    deontic := .duty fun j m => ∀ d, m = .ban d → danger.Holds j ∧ 90 ≤ d ∧ d ≤ 365 }

/-- On that reading the owner's case still collides where the court does not find the danger: the canton orders a ban the ZP rules out. -/
theorem duty_conflict_without_danger (h : ¬ danger.Holds owner) : GenuineConflict limitNatural mustBan :=
  ⟨owner,
    ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, by decide, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl, rfl⟩,
      fun _ ⟨h1, d, h2, _⟩ => h (h1 d h2).1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 32 st. 4 read only as the power to ban for up to six months. -/
def powerLegal : Norm Judgment Measure :=
  { mayBanLegal with deontic := .permission fun _ m => ∃ d, m = .ban d ∧ d ≤ 180 }

/-- On that reading nothing collides for a legal person. -/
theorem no_conflict_if_power_only : ¬ GenuineConflict powerLegal mustBan :=
  fun ⟨_, ⟨_, _, _, h1, h2⟩, _⟩ => h2 h1

end BihLaw.Findings.Bih2795CrossCheck
