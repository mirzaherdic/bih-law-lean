import BihLaw.Defeasible

/-!
# BIH-3425, cross-check (MH-2513)

Second formalization, made from the claim and the articles alone.

In Unsko-sanski kanton a candidate for a post in a primary school (Zakon o osnovnom odgoju i obrazovanju čl. 110 st. 1
tač. g) or in a preschool institution (Zakon o predškolskom odgoju i obrazovanju čl. 42 st. 1 tač. g) must be a person
against whom no criminal proceedings are conducted, whatever the offence. The FBiH Zakon o krivičnom postupku čl. 19 lets a
restriction of rights prescribed as a consequence of proceedings begin, for offences punishable by prison of up to five years
or a fine, only on the day of the convicting judgment.

The situations, the conduct and the norm of čl. 19 are shared with the cross-checks of BIH-3426, 3443, 3453 and 3458,
which import this module.
-/

namespace BihLaw.Findings.Bih3425CrossCheck

/-- What the person asks for. -/
inductive Aim where
  | primarySchoolPost | secondarySchoolPost | preschoolPost
  | primarySchoolHead | secondarySchoolHead
  | founderOfPreschool | founderOfPlayroom
  deriving DecidableEq

/-- The kinds of offence that Tuzlanski kanton's laws tell apart (used by BIH-3453 only). -/
inductive Offence where
  /-- 'krivična djela podmićivanja i protiv službene i druge odgovorne dužnosti'. -/
  | briberyOrOffice
  /-- 'krivična djela protiv spolne slobode i morala'. -/
  | sexual
  /-- One of the offences listed by name, from 'Izazivanje nacionalne, rasne i vjerske mržnje …' to 'Posebni slučajevi
  krivotvorenja isprave'. -/
  | listedByName
  | other
  deriving DecidableEq

/-- A person who asks for a post or to be a founder, and the criminal case against them. -/
structure Case where
  /-- The canton whose law governs the post or the institution. -/
  canton : String
  aim : Aim
  /-- The person is a natural person (an applicant for a post always is). -/
  naturalPerson : Bool
  /-- 'vodi se krivični postupak'. -/
  proceedingsRun : Bool
  /-- They run before a municipal or cantonal court or the Supreme Court of the Federation (ZKP čl. 1). -/
  underFbihProcedure : Bool
  /-- 'potvrđena optužnica' in those proceedings. -/
  indictmentConfirmed : Bool
  /-- 'donesena osuđujuća presuda', final or not. -/
  convictingJudgment : Bool
  offence : Offence
  /-- The highest prison term laid down for the offence, in months (0: only a fine). -/
  maxPrisonMonths : Nat
  /-- The person fails some other condition of the post or of founding, or a better candidate is chosen. -/
  otherGround : Bool
  /-- Being kept out because of the proceedings is a 'ograničenje određenih prava' in the sense of čl. 19. A reading, not a
  fact: `no_collision_if_no_restriction` is the control. -/
  exclusionRestrictsRight : Bool
  /-- The ZKP itself provides otherwise: detention, or a court's ban under čl. 140a st. 1 tač. a. -/
  procedureLawProvidesOtherwise : Bool

/-- What the body that decides does with the person. -/
inductive Decision where
  | accept
  /-- Kept out because criminal proceedings are conducted (or an indictment is confirmed). -/
  | refuseForProceedings
  | refuseOnOtherGround
  deriving DecidableEq

/-- Keeping the person out in a way the case supports: for the proceedings, or on another ground if there is one. -/
def KeptOut (s : Case) (c : Decision) : Prop :=
  c = .refuseForProceedings ∨ (s.otherGround = true ∧ c = .refuseOnOtherGround)

/-- 'krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom' (a fine alone counts
as 0 months; a fine beside prison of up to five years is covered by the term of prison). -/
def Case.Lighter (s : Case) : Prop := s.maxPrisonMonths ≤ 60

/-- The day of čl. 19 has come: the confirmed indictment, or for the lighter offences the convicting judgment. -/
def Case.ConsequencesBegun (s : Case) : Prop :=
  (s.Lighter ∧ s.convictingJudgment = true) ∨ (¬ s.Lighter ∧ s.indictmentConfirmed = true)

def zkpSource : Source := {
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20"
  article := "čl. 19" }

/-- Čl. 19: "Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove posljedice,
ako ovim zakonom nije drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom
kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice nastupaju od dana kad je donesena
osuđujuća presuda, bez obzira na to je li postala pravomoćna."
Conditions: proceedings under this law (čl. 1) run; the consequence is a restriction of rights; its day has not come.
'Ako ovim zakonom nije drugačije određeno' is the exception. Until that day nobody may be kept out for the proceedings; čl. 2
st. 2 points the same way ("Prije donošenja pravomoćne presude osumnjičeni, odnosno optuženi može biti ograničen u svojoj
slobodi i drugim pravima, samo pod uvjetima koje propisuje ovaj zakon"). -/
def procedural : Norm Case Decision where
  source := zkpSource
  scope s := s.proceedingsRun = true ∧ s.underFbihProcedure = true ∧ s.exclusionRestrictsRight = true ∧
    ¬ s.ConsequencesBegun
  exceptions := [{ source := zkpSource, holds := fun s => s.procedureLawProvidesOtherwise = true }]
  deontic := .duty fun _ c => c ≠ .refuseForProceedings

/-- A cantonal provision that keeps persons out in the cases of `scope`. -/
def bar (source : Source) (scope : Case → Prop) : Norm Case Decision where
  source := source
  scope := scope
  deontic := .duty KeptOut

/-- The reading not taken in the `conflict` theorems: the bar names the consequence, and čl. 19, which speaks of just such
rules, gives its first day. Čl. 19 is then an exception of the bar until that day. -/
def timed (n : Norm Case Decision) : Norm Case Decision :=
  { n with exceptions := [{ source := zkpSource, holds := procedural.applies }] }

/-- A bar of a canton and čl. 19 conflict in every case both govern in which there is no other ground to keep the person out. -/
theorem genuine_of (n : String) (src : Source) (scope : Case → Prop) (s : Case)
    (hj : src.jurisdiction = .canton n) (hs : scope s) (hp : procedural.applies s) (ho : s.otherGround = false) :
    GenuineConflict (bar src scope) procedural := by
  refine ⟨s, ⟨Norm.applies_of_no_exceptions rfl hs, hp, ?_⟩, ?_⟩
  · intro c ⟨h1, h2⟩
    rcases h1 with h1 | ⟨h1, _⟩
    · exact h2 h1
    · rw [ho] at h1
      cases h1
  · refine unsettled_of_order_ne ?_ (fun h => h) (fun h => h)
    show src.jurisdiction ≠ Jurisdiction.fbih
    rw [hj]
    intro h
    cases h

/-- Control: if čl. 19 gives the first day of the bar, nothing collides. Whether a provision leaves room for this reading
depends on whether it names a stage of the proceedings itself. -/
theorem not_genuine_if_timing_rule (n : Norm Case Decision) : ¬ GenuineConflict (timed n) procedural := by
  intro ⟨_, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, hg.1.2.1⟩) hg

/-- Control: if keeping the person out restricts no right in the sense of čl. 19, nothing collides. -/
theorem no_collision_if_no_restriction (n : Norm Case Decision) {s : Case} (h : s.exclusionRestrictsRight = false) :
    ¬ Collide n procedural s := by
  intro hc
  have h' := hc.2.1.1.2.2.1
  rw [h] at h'
  cases h'

/-- Control: with another ground, a refusal on that ground honours both. -/
theorem no_collision_with_other_ground (src : Source) (scope : Case → Prop) {s : Case} (h : s.otherGround = true) :
    ¬ Collide (bar src scope) procedural s := by
  intro hc
  exact hc.2.2 .refuseOnOtherGround ⟨Or.inr ⟨h, rfl⟩, fun e => by cases e⟩

/-- Control: once the day of čl. 19 has come, nothing collides. -/
theorem no_collision_once_begun (n : Norm Case Decision) {s : Case} (h : s.ConsequencesBegun) :
    ¬ Collide n procedural s :=
  fun hc => hc.2.1.1.2.2.2 h

/-! ## The provisions of BIH-3425 -/

/-- Zakon o osnovnom odgoju i obrazovanju čl. 110 st. 1: "Kandidati koji konkurišu na radna mjesta u osnovnim školama moraju
ispunjavati sljedeće opće uvjete: … g) da se protiv njega ne vodi krivični postupak." Conditions: a candidate for a post in a
primary school of the canton, and proceedings that run. No offence, penalty or stage is named; the laws of the canton name
the confirmed indictment where they mean it (čl. 122 st. 5, čl. 138 st. 12 tač. c). -/
def primary : Norm Case Decision :=
  bar { jurisdiction := .canton "Unsko-sanski"
        rank := .law
        act := "Zakon o osnovnom odgoju i obrazovanju"
        gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26"
        article := "čl. 110 st. 1 tač. g" }
    fun s => s.canton = "Unsko-sanski" ∧ s.aim = .primarySchoolPost ∧ s.proceedingsRun = true

/-- Zakon o predškolskom odgoju i obrazovanju čl. 42 st. 1: "Kandidati koji konkurišu na radna mjesta u predškolskim
ustanovama moraju ispunjavati sljedeće opće uvjete: … g) da se protiv njega ne vodi krivični postupak." -/
def preschool : Norm Case Decision :=
  bar { jurisdiction := .canton "Unsko-sanski"
        rank := .law
        act := "Zakon o predškolskom odgoju i obrazovanju"
        gazette := "Službeni glasnik Unsko-sanskog kantona 5/26"
        article := "čl. 42 st. 1 tač. g" }
    fun s => s.canton = "Unsko-sanski" ∧ s.aim = .preschoolPost ∧ s.proceedingsRun = true

/-- A person with a confirmed indictment before a municipal court of the Federation for a grave bodily injury by negligence
(Krivični zakon FBiH čl. 172 st. 5: prison of up to three years), no judgment, no detention or ban, and no other ground
against them. -/
def chargedPerson (canton : String) (aim : Aim) : Case where
  canton := canton
  aim := aim
  naturalPerson := true
  proceedingsRun := true
  underFbihProcedure := true
  indictmentConfirmed := true
  convictingJudgment := false
  offence := .other
  maxPrisonMonths := 36
  otherGround := false
  exclusionRestrictsRight := true
  procedureLawProvidesOtherwise := false

theorem procedural_applies (canton : String) (aim : Aim) : procedural.applies (chargedPerson canton aim) := by
  refine ⟨⟨rfl, rfl, rfl, ?_⟩, ?_⟩
  · intro h
    rcases h with ⟨_, h⟩ | ⟨h, _⟩
    · cases h
    · exact h (by show (36 : Nat) ≤ 60; decide)
  · intro e he h
    cases List.mem_singleton.1 he
    cases h

/-- Witness: such a person applies for a post in a primary school. Proceedings run (on any view of when they begin, since
the indictment is confirmed), so čl. 110 has them kept out, and nothing but the proceedings speaks against them. The
offence is one of up to five years and there is no judgment, so under čl. 19 the proceedings do not yet have that
consequence. The laws are of two legal orders and neither gives way in its words. -/
theorem conflict : GenuineConflict primary procedural :=
  genuine_of _ _ _ (chargedPerson "Unsko-sanski" .primarySchoolPost) rfl ⟨rfl, rfl, rfl⟩ (procedural_applies _ _) rfl

/-- The same for a post in a preschool institution. -/
theorem conflict_preschool : GenuineConflict preschool procedural :=
  genuine_of _ _ _ (chargedPerson "Unsko-sanski" .preschoolPost) rfl ⟨rfl, rfl, rfl⟩ (procedural_applies _ _) rfl

/-- The open reading: both points name no stage, only that proceedings run. If čl. 19 supplies the first day, nothing
collides for either law. -/
theorem no_conflict_if_timing_rule :
    ¬ GenuineConflict (timed primary) procedural ∧ ¬ GenuineConflict (timed preschool) procedural :=
  ⟨not_genuine_if_timing_rule _, not_genuine_if_timing_rule _⟩

end BihLaw.Findings.Bih3425CrossCheck
