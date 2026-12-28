import BihLaw.Defeasible

/-!
# BIH-2941, blind cross-check (MH-2746)

Independent second formalization, from the claim and the corpus text only.
For the misdemeanours of čl. 70 to 72 the law of Srednjobosanski kanton orders a ban on the activity in every case. ZP čl. 32 lets the
court impose one, on a natural person only if it finds a danger of new misdemeanours. A decision without the ban is allowed by
the ZP and forbidden by the canton (`conflict`); without the danger the two duties exclude each other (`conflict_no_danger`).
-/

namespace BihLaw.Findings.Bih2941CrossCheck

/-- Who committed the misdemeanour. ZP čl. 2 st. 6 knows natural and legal persons; an 'obrtnik' is a natural person. -/
inductive Offender where
  | craftsman
  /-- a natural person who is no craftsman, also a responsible person -/
  | otherNatural
  | legalPerson
  deriving DecidableEq

/-- The misdemeanours of the cantonal law. -/
inductive Offence where
  /-- čl. 70 st. 1: sells or holds a category B weapon, or acquires, holds or carries its essential parts, without a document -/
  | art70
  /-- čl. 71 st. 1: ammunition without a document, sale or handing over to whoever has none, lending against čl. 35 -/
  | art71
  /-- čl. 72 st. 1: a legal person acquires, holds or sells weapons against čl. 54 -/
  | art72
  /-- čl. 73 to 75, or another law -/
  | other
  deriving DecidableEq

/-- One misdemeanour found proved. -/
structure Situation where
  offender : Offender
  offence : Offence
  /-- committed in Srednjobosanski kanton (cantonal law čl. 1) -/
  inCanton : Bool
  /-- decided by the court, not by a misdemeanour order (ZP čl. 29 st. 3) -/
  byCourt : Bool
  /-- 'počinilo prekršaj vršeći takav poziv, djelatnost ili dužnost' (ZP čl. 32 st. 3) -/
  whileInActivity : Bool
  /-- at least 18: ZP čl. 40 st. 1 does not list čl. 32 among the articles applied to minors (added after the comparison, from the first
  module). No part for a legal person. -/
  adult : Bool
  /-- the case is one for a reprimand instead of a fine (ZP čl. 27) -/
  reprimand : Bool
  /-- a state body acting under its own rules (cantonal law čl. 2 st. 3) -/
  stateBody : Bool
  /-- reported in time under the transitional čl. 79 of the cantonal law -/
  amnesty : Bool

/-- What the decision says of the ban 'zabrana obavljanja djelatnosti'. -/
inductive Decision where
  | noBan
  | ban
  deriving DecidableEq

/-- FBiH Zakon o prekršajima at the article given. -/
def zp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article }

/-- The cantonal weapons law at the article given. -/
def cantonLaw (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o nabavci, držanju i nošenju oružja i municije"
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22"
    article }

/-- ZP čl. 32 st. 3: 'ako sud utvrdi da bi dopuštanje okrivljenom da i dalje vrši takav poziv, djelatnost ili dužnost moglo rezultirati
počinjenjem prekršaja u budućnosti'. -/
def danger : OpenTerm Situation :=
  { term := "moglo rezultirati počinjenjem prekršaja u budućnosti"
    source := zp "čl. 32 st. 3"
    decidedBy := "sud koji odlučuje o prekršaju"
    why := "A forecast the court makes from the case; the law gives no test." }

/-- When the ZP lets the court impose the ban. St. 3: 'Sud može okrivljenom fizičkom licu zabraniti vršenje … djelatnosti … ako je počinilo
prekršaj vršeći takav poziv, djelatnost ili dužnost i ako sud utvrdi …'; st. 4: 'Sud može zabraniti okrivljenom pravnom licu vršenje
određene djelatnosti'. -/
def BanAllowed (s : Situation) : Prop :=
  s.offender = .legalPerson ∨ (s.whileInActivity = true ∧ danger.Holds s)

/-- How 'može' in ZP čl. 29 st. 1 and 32 st. 3 and 4 is read. -/
inductive Reading where
  /-- the choice is the court's, and čl. 12 st. 2 ('samo kazne i zaštitne mjere predviđene ovim zakonom i u granicama koje određuje ovaj
  zakon') with čl. 113 st. 2 ('primjenjivat će se ovaj zakon') keeps it so against a cantonal law -/
  | courtsChoice
  /-- 'može' only names the measure the court has at its disposal; a law that lays down the misdemeanour may order it -/
  | mereMeans
  deriving DecidableEq

/-- ZP čl. 32 st. 3 and 4, with čl. 29 st. 1 'Sud može … izreći': the court may leave the ban out, and may impose it under the conditions
above. It covers every misdemeanour of a cantonal law (čl. 12 st. 1). In force since 14. 8. 2014. Čl. 113 st. 2 reads 'drugi zakoni u
Federaciji', which takes in cantonal laws; `overrides` works within one legal order only and is left out: across orders the clause
tells which norm to apply, it does not remove the collision. -/
def federal (r : Reading) : Norm Situation Decision where
  source := zp "čl. 32 st. 3 i 4, čl. 12 st. 2, čl. 113 st. 2"
  enacted := 20140814
  scope s := s.byCourt = true ∧ (s.offender = .legalPerson ∨ s.adult = true)
  exceptions := [{ source := cantonLaw "čl. 70 st. 3, 71 st. 4, 72 st. 2", holds := fun s => r = .mereMeans ∧ s.offence ≠ .other }]
  deontic := .permission fun s d => d = .noBan ∨ BanAllowed s

/-- ZP čl. 32 st. 3 as the limit it sets: no ban on a natural person without its two conditions. -/
def federalLimit : Norm Situation Decision where
  source := zp "čl. 32 st. 3"
  enacted := 20140814
  scope s := s.byCourt = true ∧ s.offender ≠ .legalPerson ∧ s.adult = true ∧ ¬ (s.whileInActivity = true ∧ danger.Holds s)
  deontic := .duty fun _ d => d = .noBan

/-- Cantonal law čl. 70 st. 3 and 71 st. 4: 'Za prekršaje iz stava (1) ovoga člana obrtniku se obavezno izriče sigurnosna mjera zabrana
obavljanja djelatnosti'; čl. 72 st. 2: 'Za prekršaje iz stava (1) ovoga člana, uz novčanu kaznu, izriče se i sigurnosna mjera zabrana
obavljanja djelatnosti'. The 'sigurnosna mjera' is the protective measure of ZP čl. 28 st. 2 tač. 2 under another name. Čl. 70 and 71
order it for craftsmen only, čl. 72 for legal persons. A reprimand (ZP čl. 27) is given instead of the fine beside which the measure
stands, so those cases are left out. The issue is of October 2014, without a day; 1. 11. 2014 stands for the eighth day after it. -/
def cantonal : Norm Situation Decision where
  source := cantonLaw "čl. 70 st. 3, čl. 71 st. 4, čl. 72 st. 2"
  enacted := 20141101
  scope s := s.inCanton = true ∧
    ((s.offender = .craftsman ∧ (s.offence = .art70 ∨ s.offence = .art71)) ∨ (s.offender = .legalPerson ∧ s.offence = .art72))
  exceptions :=
    [{ source := zp "čl. 27", holds := fun s => s.reprimand = true },
     { source := cantonLaw "čl. 2 st. 3", holds := fun s => s.stateBody = true },
     { source := cantonLaw "čl. 79 st. 3", holds := fun s => s.amnesty = true }]
  deontic := .duty fun _ d => d = .ban

/-- A gunsmith in Travnik, a craftsman, held in the workshop a category B rifle for which there was no document. -/
def witness : Situation :=
  { offender := .craftsman, offence := .art70, inCanton := true, byCourt := true, whileInActivity := true
    adult := true, reprimand := false, stateBody := false, amnesty := false }

/-- A trading company in Travnik holds weapons it acquired for sale without the approval of čl. 54 st. 1. -/
def companyWitness : Situation :=
  { witness with offender := .legalPerson, offence := .art72 }

/-- Each of the three cantonal rules: a craftsman under čl. 70 or 71, a legal person under čl. 72. -/
theorem conflict_for_each_rule (o : Offender) (f : Offence)
    (h : (o = .craftsman ∧ (f = .art70 ∨ f = .art71)) ∨ (o = .legalPerson ∧ f = .art72)) :
    GenuineConflict (federal .courtsChoice) cantonal := by
  refine ⟨{ witness with offender := o, offence := f }, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .noBan, Or.inl rfl, by simp⟩,
    unsettled_of_order_ne (by simp [federal, cantonal, zp, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [federal, witness]
  · simp [federal]
  · exact ⟨rfl, h⟩
  · simp [cantonal, witness]

/-- A gunsmith in Travnik held in the workshop a category B rifle without a document (čl. 70 st. 1 tač. a) and is fined by the court. ZP čl. 32
st. 3 lets the court leave the ban on the activity out; čl. 70 st. 3 of the cantonal law orders it. The danger of new misdemeanours
is not needed: whatever the court finds on it, it may leave the ban out. -/
theorem conflict : GenuineConflict (federal .courtsChoice) cantonal :=
  conflict_for_each_rule .craftsman .art70 (Or.inl ⟨rfl, Or.inl rfl⟩)

/-- The same for the legal person of čl. 72 (ZP čl. 32 st. 4). -/
theorem conflict_legal_person : GenuineConflict (federal .courtsChoice) cantonal :=
  conflict_for_each_rule .legalPerson .art72 (Or.inr ⟨rfl, rfl⟩)

/-- Where the court finds no danger, the ZP forbids the ban on the craftsman that the canton orders: no decision keeps to both. This
does not depend on how 'može' is read. -/
theorem conflict_no_danger (h : ¬ danger.Holds witness) : GenuineConflict federalLimit cantonal := by
  refine ⟨witness, ⟨⟨⟨rfl, by simp [witness], rfl, fun hd => h hd.2⟩, by simp [federalLimit]⟩, ⟨?_, ?_⟩, ?_⟩,
    unsettled_of_order_ne (by simp [federalLimit, cantonal, zp, cantonLaw]) (fun h => h) (fun h => h)⟩
  · simp [cantonal, witness]
  · simp [cantonal, witness]
  · rintro d ⟨h1, h2⟩
    exact absurd (h1.symm.trans h2) (by decide)

/-- Control: if 'može' only named a measure that the cantonal law may order, the permission to leave it out would not reach these
misdemeanours. -/
theorem no_conflict_if_mere_means : ¬ GenuineConflict (federal .mereMeans) cantonal := by
  rintro ⟨s, ⟨ha, hb, _⟩, _⟩
  apply ha.2 _ (List.mem_singleton.2 rfl)
  refine ⟨rfl, ?_⟩
  rcases hb.1.2 with ⟨_, h | h⟩ | ⟨_, h⟩ <;> simp [h]

/-- Control: a ban is allowed under both laws for the company, so only the choice to leave it out collides there. -/
theorem ban_on_company_meets_both : BanAllowed companyWitness := Or.inl rfl

end BihLaw.Findings.Bih2941CrossCheck
