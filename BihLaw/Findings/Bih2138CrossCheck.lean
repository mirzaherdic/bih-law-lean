import BihLaw.Defeasible

/-!
# BIH-2138, cross-check (MH-2676)

Second formalization, written without reading `BihLaw.Findings.Bih2138` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

* Kanton Sarajevo, Zakon o socijalnoj zaštiti … (ZSZ), čl. 173 st. 1: "Novčanom kaznom u iznosu od 2.000,00 do 15.000,00 KM
  kaznit će se za prekršaj ustanova odnosno subjekt, ako: 1) korisniku, protivno odredbama ovog zakona, uskrati ili ograniči
  prava koja mu pripadaju". St. 2: "Za prekršaj iz stava 1. ovog člana kaznit će se i odgovorna osoba u ustanovi i odgovorna
  osoba u općinskoj službi za upravu, …".
* FBiH Zakon o prekršajima (ZoP), čl. 10: "Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne
  zajednice."

**Readings.**

* *Whose act the denial is.* The rights of families with children, the 'dodatak na djecu' of čl. 132 and 136 among them, are
  decided at first instance by the 'općinski načelnik' (čl. 131), whose 'Služba za upravu' does the work (čl. 4 st. 2). The
  mayor is an organ of the municipality (FBiH Zakon o principima lokalne samouprave čl. 12, 14), and the municipality is the
  legal person (its čl. 6; cantonal Zakon o lokalnoj samoupravi čl. 4 st. 1). Misdemeanours are committed by natural and legal
  persons (ZoP čl. 2 st. 6), so a misdemeanour of the service, which is no person, is the municipality's.
* *The municipality is a 'subjekt'.* The word is not defined. FBiH Zakon o osnovama socijalne zaštite (ZOSZ) čl. 3 st. 1 says who
  carries on the activity: "ustanove socijalne zaštite ili općinska služba za upravu"; čl. 173 st. 1 has 'ustanova odnosno
  subjekt' in the same places. St. 2 punishes for the misdemeanour 'iz stava 1.' **also** ('i') the responsible person in the
  municipal service, so it takes st. 1 to reach what that service does. An inference, not a definition: the reading that leaves
  the municipality out of 'subjekt' is the control `no_conflict_if_municipality_no_subject`.
* *Not the responsible person*: st. 2 punishes that person, and ZoP čl. 10 does not name them. No conflict there.
* *'Kaznit će se'* orders the court to hold the offender liable and to fine it. A milder outcome under ZoP (čl. 19 and the other
  sanctions) is still one for a liable offender; the module leaves it open, so the conflict does not rest on the minimum.

**Priority.** Different legal orders, and neither text yields. ZoP čl. 113 st. 2 ("U slučaju da su drugi zakoni u Federaciji u
suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon") names the norm to apply and settles nothing under the method
(`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2138CrossCheck

open BihLaw

def zsz (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25",
    article }

def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Against whom the misdemeanour proceedings run. -/
inductive Accused where
  /-- 'ustanova', e.g. the Kantonalni centar za socijalni rad (ZSZ čl. 4 st. 1) -/
  | institution
  /-- 'općina', for what its mayor and administrative service did -/
  | municipality
  /-- another of ZOSZ čl. 4: organisations, citizens, foreign persons -/
  | otherPerformer
  /-- the responsible person of st. 2 -/
  | responsiblePerson
  deriving Repr, DecidableEq

/-- 'ustanova odnosno subjekt': whoever carries on the activity under ZOSZ čl. 3 st. 1 and čl. 4. -/
def Accused.Subject : Accused → Prop
  | .responsiblePerson => False
  | _ => True

/-- One case before the misdemeanour court.

* `beneficiary`: the family is a 'korisnik' to whom the right belongs under the ZSZ (for the allowance: čl. 132, 136, 137).
* `deniedOrRestricted`: the accused denied or restricted the right.
* `contraryToLaw`: 'protivno odredbama ovog zakona'.
* `culpable`: unlawful and culpable, negligence being enough (ZoP čl. 2 st. 2, 3 and 5).
* `mitigated`: the circumstances in which ZoP lets the court go below the prescribed fine or give a milder sanction.
* `committedOn`: `YYYYMMDD`. -/
structure Case where
  accused : Accused
  beneficiary : Bool
  deniedOrRestricted : Bool
  contraryToLaw : Bool
  culpable : Bool
  mitigated : Bool
  committedOn : Nat
  deriving Repr, DecidableEq

/-- What the court does. -/
inductive Ruling where
  /-- the accused is not held liable -/
  | notLiable
  /-- liable, fined so many KM -/
  | fined (amount : Nat)
  /-- liable, with a milder sanction than a fine -/
  | milder
  deriving Repr, DecidableEq

def Case.Item1 (k : Case) : Prop :=
  k.beneficiary = true ∧ k.deniedOrRestricted = true ∧ k.contraryToLaw = true ∧ k.culpable = true ∧
    20180713 ≤ k.committedOn

/-- ZSZ čl. 173 st. 1 tač. 1 (amounts of 28/18, in force since 13 July 2018): the 'ustanova odnosno subjekt' is fined 2.000 to
15.000 KM; in mitigating circumstances any sanction will do, but the offender is still held liable. -/
def fineSubject : Norm Case Ruling :=
  { source := zsz "čl. 173 st. 1 tač. 1; čl. 173 st. 2; čl. 131"
    enacted := 20180713
    scope := fun k => k.accused.Subject ∧ k.Item1
    deontic := .duty fun k r =>
      match r with
      | .notLiable => False
      | .fined x => (2000 ≤ x ∧ x ≤ 15000) ∨ (k.mitigated = true ∧ x < 2000)
      | .milder => k.mitigated = true }

/-- ZoP čl. 10 with čl. 113 st. 2: a municipality cannot be liable for a misdemeanour, whatever it did. In force since
14 August 2014. The article names other bodies too, none of which is an `Accused` here. -/
def municipalityNotLiable : Norm Case Ruling :=
  { source := zop "čl. 10; čl. 113 st. 2"
    enacted := 20140814
    scope := fun k => k.accused = .municipality ∧ 20140814 ≤ k.committedOn
    deontic := .duty fun _ r => r = .notLiable }

theorem unsettled :
    ¬ Settled fineSubject municipalityNotLiable ∧ ¬ Settled municipalityNotLiable fineSubject :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Every such denial by a municipality collides, mitigated or not. -/
theorem conflict_each {k : Case} (hm : k.accused = .municipality) (h1 : k.Item1) :
    GenuineConflictAt fineSubject municipalityNotLiable k := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨by rw [hm]; trivial, h1⟩,
    Norm.applies_of_no_exceptions rfl ⟨hm, Nat.le_trans (by decide) h1.2.2.2.2⟩, ?_⟩, unsettled⟩
  intro r ⟨hf, hn⟩
  have hn' : r = .notLiable := hn
  subst hn'
  exact hf

/-- A municipality of the canton whose mayor in September 2026 stops, contrary to čl. 136, the child allowance of a family
with three children that has the right to it, without mitigating circumstances. -/
def witness : Case :=
  { accused := .municipality, beneficiary := true, deniedOrRestricted := true, contraryToLaw := true, culpable := true,
    mitigated := false, committedOn := 20260901 }

/-- In the witness čl. 173 st. 1 has the municipality fined for the misdemeanour, and ZoP čl. 10 says that it cannot be
liable for one: no ruling does both. -/
theorem conflict : GenuineConflict fineSubject municipalityNotLiable :=
  ⟨witness, conflict_each rfl ⟨rfl, rfl, rfl, rfl, by decide⟩⟩

/-! ## Controls -/

/-- The reading not taken: 'subjekt' does not reach the municipality, and st. 2 punishes its responsible person alone. -/
def fineSubjectNarrow : Norm Case Ruling :=
  { fineSubject with scope := fun k => k.accused.Subject ∧ k.accused ≠ .municipality ∧ k.Item1 }

/-- Then no case falls under both norms. -/
theorem no_conflict_if_municipality_no_subject : ¬ GenuineConflict fineSubjectNarrow municipalityNotLiable :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.1.2.1 hb.1.1

/-- Whoever else is accused (the Centre, another performer, the responsible person of st. 2) is in no conflict. -/
theorem no_conflict_for_others {k : Case} (h : k.accused ≠ .municipality) :
    ¬ GenuineConflictAt fineSubject municipalityNotLiable k :=
  fun hg => h hg.1.2.1.1.1

end BihLaw.Findings.Bih2138CrossCheck
