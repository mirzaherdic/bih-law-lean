import BihLaw.Patterns.Numeric

/-!
# Bih2908, second formalization (MH-2761)

The parent of a child under 14 who quarrels loudly in a public place for want of supervision, in Kanton Sarajevo: the
canton's own fine for the parent against the fine for the child's offence, which FBiH Zakon o prekršajima
čl. 40 st. 7 lays on the parent 'kao da ga je sam učinio'. Written without opening the first module.
-/

namespace BihLaw.Findings.Bih2908CrossCheck

open BihLaw BihLaw.Patterns

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o prekršajima protiv javnog reda i mira"
    gazette := "Službene novine Kantona Sarajevo 18/07, 7/08, 34/20"
    article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article := article }

/-- FBiH čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će
se ovaj zakon." It names the norm to apply; across two legal orders it does not settle the pair. -/
def otherLawInFederation (src : Source) : Prop :=
  src.rank = .law ∧ (src.jurisdiction = .fbih ∨ ∃ n, src.jurisdiction = .canton n) ∧ src.act ≠ "Zakon o prekršajima"

inductive Carer where
  | parent | adopter | guardian | someoneElse
  deriving DecidableEq

/-- The child's offence under the cantonal law, by the paragraph of čl. 8 that fines it. -/
inductive ChildOffence where
  /-- st. 1 tač. a: "ko na javnom mjestu narušava javni red i mir svađom, vikom, nepristojnim ili drskim ponašanjem", 100,00 KM. -/
  | quarrel
  | paragraph2 | paragraph3 | paragraph4 | paragraph5
  deriving DecidableEq

/-- The canton's own range for the offence (čl. 8 st. 1 to 5); st. 1 is a fixed fine. -/
def ChildOffence.least : ChildOffence → Qty .fening
  | .quarrel => km 100
  | .paragraph2 => km 200
  | .paragraph3 => km 300
  | .paragraph4 => km 400
  | .paragraph5 => km 500

def ChildOffence.most : ChildOffence → Qty .fening
  | .quarrel => km 100
  | .paragraph2 => km 600
  | .paragraph3 => km 900
  | .paragraph4 => km 1200
  | .paragraph5 => km 1500

structure Case where
  carer : Carer
  childAge : Nat
  /-- The hour (0 to 23) in which the child acted. -/
  hour : Nat
  offence : ChildOffence
  /-- 'propuštanje dužnog nadzora' (FBiH). -/
  supervisionOmitted : Bool
  /-- 'propuštanje dužnog staranja' (canton); the canton goes on 'takav nadzor', so it means this supervision. -/
  careOmitted : Bool
  /-- The offence is the consequence of the omission. -/
  causedByOmission : Bool
  /-- 'u mogućnosti … da takav nadzor vrši'. -/
  ableToSupervise : Bool
  /-- FBiH čl. 19: no graver consequences, and mitigating circumstances that show a milder fine is enough. -/
  mitigation : Bool
  /-- FBiH čl. 27: the conditions of a reprimand instead of a fine. -/
  reprimand : Bool

def Case.isCarer (s : Case) : Prop := s.carer ≠ .someoneElse

/-- 23,00 to 06,00. -/
def Case.night (s : Case) : Prop := 23 ≤ s.hour ∨ s.hour < 6

/-- FBiH čl. 19: "propisana kazna može se ublažiti tako što će se izreći kazna ispod najmanje mjere kazne". -/
def mitigated : Exception Case := { source := fbihSource "čl. 19", holds := fun s => s.mitigation = true }

/-- FBiH čl. 27 st. 1: a reprimand for an offence fined up to 3.000 KM. -/
def reprimanded : Exception Case := { source := fbihSource "čl. 27 st. 1", holds := fun s => s.reprimand = true }

/-- KS čl. 8 st. 5 tač. l: for a minor under 16 who acted between 23,00 and 06,00 the same omission is fined 500 to
1.500 KM; that item takes the case from st. 4 tač. f. -/
def nightItem : Exception Case :=
  { source := cantonSource "čl. 8 st. 5 tač. l", holds := fun s => s.childAge < 16 ∧ s.night }

/-- KS čl. 8 st. 4 tač. f: "Novčanom kaznom od 400,00 do 1.200,00 KM će se kazniti za prekršaj: … roditelj,
usvojilac, odnosno staralac maloljetnika koji je učinio prekršaj protiv javnog reda i mira propisan ovim zakonom,
ako je izvršenje prekršaja posljedica njegovog propuštanja dužnog staranja o maloljetniku, a u mogućnosti je da
takav nadzor vrši." 'Maloljetnik' has no lower age: the act itself writes 'starijeg maloljetnika (od 16 do 18
godina starosti)' and 'maloljetnika mlađeg od 16 godina' where it means a group. -/
def cantonFine : Norm Case (Qty .fening) :=
  { source := cantonSource "čl. 8 st. 4 tač. f"
    scope := fun s => s.isCarer ∧ s.childAge < 18 ∧ s.careOmitted = true ∧ s.causedByOmission = true ∧
      s.ableToSupervise = true
    exceptions := [nightItem, mitigated, reprimanded]
    deontic := within (fun _ => km 400) (fun _ => km 1200) }

/-- FBiH čl. 40 st. 7: "Kada je maloljetnik koji nije navršio 14 godina počinio prekršaj zbog propuštanja dužnog
nadzora roditelja, usvojitelja, odnosno staratelja, a ove osobe su bile u mogućnosti da takav nadzor vrše,
roditelj, usvojitelj ili staratelj maloljetnika bit će kažnjen za prekršaj kao da ga je sam učinio." The fine is
the one the canton lays down for the child's offence. The article has no exception for another rule of a law; st. 8
lets a law fine the parent of a minor of 14 to 18 only. -/
def asIfOwn : Norm Case (Qty .fening) :=
  { source := fbihSource "čl. 40 st. 7"
    scope := fun s => s.isCarer ∧ s.childAge < 14 ∧ s.supervisionOmitted = true ∧ s.causedByOmission = true ∧
      s.ableToSupervise = true
    exceptions := [mitigated, reprimanded]
    overrides := otherLawInFederation
    deontic := within (fun s => s.offence.least) (fun s => s.offence.most) }

/-- A mother could have watched her child of twelve and did not; at five in the afternoon the child shouts and quarrels in the
street. No mitigating circumstances, no conditions of a reprimand. -/
def witness : Case :=
  { carer := .parent, childAge := 12, hour := 17, offence := .quarrel, supervisionOmitted := true
    careOmitted := true, causedByOmission := true, ableToSupervise := true, mitigation := false, reprimand := false }

theorem collide : Collide cantonFine asIfOwn witness := by
  refine ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩
  · simp [cantonFine, Case.isCarer, Case.night, witness]
  · simp [cantonFine, nightItem, mitigated, reprimanded, Case.night, witness]
  · simp [asIfOwn, Case.isCarer, witness]
  · simp [asIfOwn, mitigated, reprimanded, witness]
  · intro c ⟨h₁, h₂⟩
    have a : (40000 : Nat) ≤ c.val := h₁.1
    have b : c.val ≤ 10000 := h₂.2
    omega

/-- The canton fines the parent at least 400 KM; the federal law has them fined as the child's offence is, 100 KM.
No fine is both. The two laws belong to two legal orders, so only čl. 113 st. 2 speaks to the pair, and it says
which law applies without curing the cantonal one. -/
theorem conflict : GenuineConflict cantonFine asIfOwn :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [cantonFine, asIfOwn, cantonSource, fbihSource])
    (fun h => h) (fun h => h)⟩

/-- The clause of čl. 113 st. 2 does reach the cantonal law. -/
theorem clause_reaches_canton : asIfOwn.overrides cantonFine.source := by
  refine ⟨rfl, Or.inr ⟨_, rfl⟩, ?_⟩
  simp [cantonFine, cantonSource]

/-! ## Controls -/

/-- With the conditions of mitigation (čl. 19) nothing collides. -/
theorem no_collision_if_mitigated (s : Case) (h : s.mitigation = true) : ¬ Collide cantonFine asIfOwn s :=
  not_collide_of_defeated_right ⟨mitigated, by simp [asIfOwn], h⟩

/-- Where the child took part in a fight (st. 5) the two ranges meet: the finding is not about every offence. -/
theorem no_clash_for_fight :
    ¬ Deontic.Clash cantonFine.deontic asIfOwn.deontic { witness with offence := .paragraph5 } := by
  intro h
  refine h (km 600) ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩⟩ <;> decide

/-- The other reading of the number of misdemeanours: if the parent's omission and the child's offence laid on the
parent were two (čl. 24), each would have its own fine and both ranges could be kept. -/
theorem no_collision_if_two :
    ∃ own asChild : Qty .fening, (km 400 ≤ own ∧ own ≤ km 1200) ∧
      (witness.offence.least ≤ asChild ∧ asChild ≤ witness.offence.most) :=
  ⟨km 400, km 100, by decide, by decide⟩

/-- The other reading of the canton's 'maloljetnik', kept to those who can be tried (14 and over, čl. 40 st. 2 and
8): no case would fall under both. The cantonal text has no such lower limit. -/
theorem no_shared_case_if_minor_from_14 (s : Case) (h : 14 ≤ s.childAge) : ¬ Collide cantonFine asIfOwn s := by
  intro hc
  have : s.childAge < 14 := hc.2.1.1.2.1
  omega

end BihLaw.Findings.Bih2908CrossCheck
