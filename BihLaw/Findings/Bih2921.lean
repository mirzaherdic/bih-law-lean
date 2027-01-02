import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2921: the fine for an entrepreneur in Bosansko-podrinjski kanton for one weapons misdemeanour: 10.000 to 15.000 KM (čl. 76 st. 1) vs 2.000 to 3.000 KM (čl. 76 st. 2)

Formalized in MH-2045, alike with BIH-2920 (the same construction in the other canton's law).

Zakon o nabavljanju, držanju i nošenju oružja i municije (Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23).
The act is printed in Cyrillic; the quotes are transliterated here.
Čl. 76 st. 1: 'Novčanom kaznom od 10.000,00 do 15.000,00 KM kaznit će se za prekršaj: … cc) pravno lice i poduzetnik koji se bavi posredovanjem u
prometu oružja i municije bez odobrenja nadležne policijske uprave (član 63. stav (1) ovog Zakona),' st. 2: 'Za prekršaje iz stava (1) ovog člana
kazniće se novčanom kaznom od 2.000,00 do 3.000,00 KM i odgovorno lice u pravnom licu i poduzetnik.'
Čl. 63 st. 1: 'Posredovanjem (brokeringom) u prometu oružja, bitnih dijelova oružja i municije mogu se baviti pravna lica i poduzetnici koji prije
upisa u sudski registar, odnosno registar preduzetnika, za to dobiju odobrenje nadležne policijske uprave …'. Čl. 5 tač. b item 13: 'Samostalni
poduzetnik je fizičko lice koje na osnovu posebnih propisa obavlja registrovanu djelatnost'.

Modelling choices.
* Situation: who is before the misdemeanour court, and the breach of tač. cc (čl. 63 st. 1). Conduct: the fine, in KM.
* **The entrepreneur is named in both paragraphs.** St. 2 has 'poduzetnik' in the nominative, as a second person who is fined beside 'odgovorno lice
  u pravnom licu'. Where the act means someone who works for him it writes 'kod poduzetnika' (čl. 21 st. 1 tač. b, heading of čl. 41). The reading 'the responsible person in a legal person and
  at an entrepreneur' is a control (`no_collision_if_employee`).
* **One misdemeanour.** St. 2 punishes 'prekršaje iz stava (1)', the same ones. For a legal person the two paragraphs reach two persons, the
  legal person and its responsible person. An entrepreneur is one natural person (čl. 5 tač. b item 13), so the two ranges bound the one fine for the one act
  (FBiH Zakon o prekršajima, 63/14 and 19/25, čl. 24 has nothing to join). Controls: two misdemeanours, or two fines side by side
  (`no_collision_if_two_fines`).
* **Mitigation.** Čl. 19 of the Zakon o prekršajima lets a fine go below the minimum, not below the least statutory amount (čl. 22 st. 4: 50 KM
  for a responsible person, 500 KM for a legal person, 100 KM for a person with an independent business). It lifts floors, not ceilings, so it is
  part of the compliant fines. The witness has no mitigating circumstances.
* **Priority.** One act, no clause on priority. The persons st. 1 names and those st. 2 names cross: only st. 1 has the legal person, only st. 2
  its responsible person. Compared person by person, the rules on the entrepreneur have the same conditions (`genuine_if_persons_apart`). Only
  if one side is divided and the other not would one of them be special (`settled_if_only_second_divided`); the method divides both or neither
  (`docs/method/conflicts.md` and its part on fines, 'Two fine ranges for one act').
-/

namespace BihLaw.Findings.Bih2921

/-- Who is before the court. -/
inductive Offender where
  /-- 'pravno lice' -/
  | legalPerson
  /-- 'odgovorno lice u pravnom licu' -/
  | responsible
  /-- 'poduzetnik', a natural person -/
  | entrepreneur
  deriving DecidableEq, Repr

structure Case where
  offender : Offender
  /-- The offender's business brokers weapons or ammunition ('se bavi posredovanjem u prometu oružja i municije'). -/
  brokers : Bool
  /-- It has the approval of čl. 63 st. 1. -/
  approval : Bool
  /-- The court finds the grounds of čl. 19 of the Zakon o prekršajima and mitigates the fine. -/
  mitigated : Bool
  deriving Repr

/-- The least statutory fine, in KM (Zakon o prekršajima čl. 22 st. 4). -/
def leastFine : Offender → Nat
  | .legalPerson => 500
  | .responsible => 50
  | .entrepreneur => 100

/-- The breach of čl. 63 st. 1 that čl. 76 st. 1 tač. cc punishes: brokering without the approval. -/
def Breach (s : Case) : Prop :=
  s.brokers = true ∧ s.approval = false

def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law
    act := "Закон о набављању, држању и ношењу оружја и муниције"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article }

/-- A fine within a range, or below its minimum when it is mitigated. -/
def Within (lo hi : Nat) (s : Case) (c : Nat) : Prop :=
  (lo ≤ c ∨ (s.mitigated = true ∧ leastFine s.offender ≤ c)) ∧ c ≤ hi

/-- čl. 76 st. 1: 'Novčanom kaznom od 10.000,00 do 15.000,00 KM kaznit će se za prekršaj: … cc) pravno lice i poduzetnik koji se bavi posredovanjem u
prometu oružja i municije bez odobrenja nadležne policijske uprave (član 63. stav (1) ovog Zakona)'.

Conditions encoded: the offender is a legal person or an entrepreneur, and the breach. Compliant: a fine of 10.000 to 15.000 KM. -/
def paragraph1 : Norm Case Nat :=
  { source := src "čl. 76 st. 1 tač. cc"
    scope := fun s => (s.offender = .legalPerson ∨ s.offender = .entrepreneur) ∧ Breach s
    deontic := .duty (Within 10000 15000) }

/-- čl. 76 st. 2: 'Za prekršaje iz stava (1) ovog člana kazniće se novčanom kaznom od 2.000,00 do 3.000,00 KM i odgovorno lice u pravnom licu i
poduzetnik.'

Conditions encoded: the offender is the responsible person in a legal person or an entrepreneur, and the breach is a misdemeanour of st. 1.
Compliant: a fine of 2.000 to 3.000 KM. -/
def paragraph2 : Norm Case Nat :=
  { source := src "čl. 76 st. 2"
    scope := fun s => (s.offender = .responsible ∨ s.offender = .entrepreneur) ∧ Breach s
    deontic := .duty (Within 2000 3000) }

/-- An entrepreneur with a registered trade also brokers sales of weapons, without the approval of čl. 63 st. 1. No mitigating circumstances. -/
def witness : Case :=
  { offender := .entrepreneur, brokers := true, approval := false, mitigated := false }

theorem witness_breach : Breach witness := ⟨rfl, rfl⟩

theorem collide : Collide paragraph1 paragraph2 witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, witness_breach⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, witness_breach⟩, ?_⟩
  intro c ⟨⟨h1, _⟩, _, h2⟩
  rcases h1 with h1 | h1
  · omega
  · exact Bool.noConfusion h1.1

/-- The persons cross: the legal person is under st. 1 alone, its responsible person under st. 2 alone. -/
theorem persons_cross : ¬ MoreSpecific paragraph1 paragraph2 ∧ ¬ MoreSpecific paragraph2 paragraph1 :=
  ⟨not_moreSpecific_of (t := { witness with offender := .legalPerson }) ⟨Or.inl rfl, witness_breach⟩
      (fun h => h.1.elim (fun e => Offender.noConfusion e) (fun e => Offender.noConfusion e)),
    not_moreSpecific_of (t := { witness with offender := .responsible }) ⟨Or.inl rfl, witness_breach⟩
      (fun h => h.1.elim (fun e => Offender.noConfusion e) (fun e => Offender.noConfusion e))⟩

/-- The witness in words: an entrepreneur with a registered trade also brokers sales of weapons, without the approval of čl. 63 st. 1. St. 1 asks for at least 10.000 KM, st. 2 for at most 3.000 KM, for the same misdemeanour of
the same person. One act, crossing conditions, no clause on priority: the conflict is genuine. -/
theorem conflict : GenuineConflict paragraph1 paragraph2 :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl persons_cross.1 persons_cross.2
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- St. 1 and st. 2 for the entrepreneur alone. -/
def paragraph1Entrepreneur : Norm Case Nat :=
  { paragraph1 with scope := fun s => s.offender = .entrepreneur ∧ Breach s }

def paragraph2Entrepreneur : Norm Case Nat :=
  { paragraph2 with scope := fun s => s.offender = .entrepreneur ∧ Breach s }

/-- Person by person the two rules have the same conditions, and the conflict is genuine too. -/
theorem genuine_if_persons_apart : GenuineConflict paragraph1Entrepreneur paragraph2Entrepreneur :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, witness_breach⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, witness_breach⟩, collide.2.2⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The reading not taken: with st. 2 divided by person and st. 1 whole, st. 2 would be the special rule for the entrepreneur and the lower
range would prevail. -/
theorem settled_if_only_second_divided : Settled paragraph2Entrepreneur paragraph1 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inr h.1, h.2⟩, { witness with offender := .legalPerson }, ⟨Or.inl rfl, witness_breach⟩,
      fun h => Offender.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 if it named only responsible persons, in a legal person or at an entrepreneur. -/
def paragraph2Employee : Norm Case Nat :=
  { paragraph2 with scope := fun s => s.offender = .responsible ∧ Breach s }

theorem no_collision_if_employee (s : Case) : ¬ Collide paragraph1 paragraph2Employee s := by
  intro ⟨h1, h2, _⟩
  have e : s.offender = .responsible := h2.1.1
  rcases h1.1.1 with h | h <;> rw [e] at h <;> exact Offender.noConfusion h

/-- A mitigated fine can keep both paragraphs: 2.500 KM. -/
theorem no_collision_if_mitigated : ¬ Collide paragraph1 paragraph2 { witness with mitigated := true } :=
  fun h => h.2.2 2500 ⟨⟨Or.inr ⟨rfl, by decide⟩, by decide⟩, Or.inl (by decide), by decide⟩

/-- A fine under each paragraph: for two misdemeanours (Zakon o prekršajima čl. 24), or two fines side by side if 'i' in st. 2 ordered that. -/
structure Fines where
  under1 : Nat
  under2 : Nat

def paragraph1Own : Norm Case Fines :=
  { source := paragraph1.source, scope := paragraph1.scope, deontic := .duty fun s f => Within 10000 15000 s f.under1 }

def paragraph2Own : Norm Case Fines :=
  { source := paragraph2.source, scope := paragraph2.scope, deontic := .duty fun s f => Within 2000 3000 s f.under2 }

/-- The reading not taken: where each range bounds its own fine, nothing collides. -/
theorem no_collision_if_two_fines (s : Case) : ¬ Collide paragraph1Own paragraph2Own s :=
  fun h => h.2.2 ⟨10000, 2000⟩ ⟨⟨Or.inl (Nat.le_refl _), by decide⟩, Or.inl (Nat.le_refl _), by decide⟩

end BihLaw.Findings.Bih2921
