import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3576: VAT or excise over 20.000 KM evaded at import with a forged document: one to ten years (čl. 216 st. 2) vs six months to five years (čl. 210 st. 1); over 80.000 KM at least three years (čl. 216 st. 3) vs one to ten (čl. 210 st. 3)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2453.

Čl. 210 is the text of 8/10; čl. 216 is still as 37/03 wrote it.

Modelling choices.
* VAT and excise due at import fall under both articles. Čl. 210: 'davanja propisana poreznim zakonodavstvom Bosne i Hercegovine'; VAT is paid on 'uvoz dobara u Bosnu i Hercegovinu' (VAT law čl. 3 t. 2, čl. 11 st. 2). Čl. 216:
  'carine ili drugih dadžbina koje se plaćaju pri uvozu robe'. The customs law's own term 'uvozne dažbine' (čl. 4 r) is narrower, customs and charges of equal effect; the Krivični zakon does not use it and says 'drugih', and the
  rulebook on the control of indirect taxes (čl. 49) speaks of 'drugih indirektnih poreza koji se naplaćuju pri uvozu'. If čl. 216 had only the customs term, the witness would be outside it: `outside_216_if_customs_term`.
* Customs duty is not counted as a tax under čl. 210.
* Is one offence the special one? The conditions cross: čl. 216 reaches customs duty and is complete with the forged paper and the intent; čl. 210 reaches taxes inside the country and other false data, and needs the evasion. If only
  completed evasions are compared, čl. 216 is the narrower (`settled_if_only_completed`); if only forged papers at import, čl. 210 is (`settled_if_only_forged`). The two point opposite ways and the text states neither. If the attempt
  of čl. 210 (čl. 26 st. 1) is counted with it, the conditions still cross by the customs duty (`conflict_if_attempt_counts`), but for import taxes alone čl. 216 is then the narrower (`settled_if_attempt_and_only_import_tax`).
* One offence described twice (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same person, the same tax debt, the same loss to the treasury. Only čl. 216 adds something, the forged paper as the means.
  Were they two, nothing would collide: `no_collision_if_two`.
* Conduct: the prison sentence for the act, in months. A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it
  (čl. 48 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). 'Najmanje tri godine' runs to the
  general maximum of 20 years (čl. 42 st. 1). Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: every witness sentence is above a ceiling.
-/

namespace BihLaw.Findings.Bih3576

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- A person acts to avoid charges. Amounts in KM. -/
structure Case where
  /-- VAT and excise due at the import. -/
  importTax : Nat
  /-- Customs duty and other import charges that are no taxes. -/
  customsDuty : Nat
  /-- Taxes of Bosnia and Herzegovina due inside the country. -/
  inlandTax : Nat
  /-- 'načini ili podnese carinskom organu krivotvorenu carinsku ispravu, uvjerenje ili drugi dokument koji je lažan' (čl. 216 st. 1) -/
  forgedPaper : Bool
  /-- 'nepružanjem zahtijevanih podataka ili pružanjem lažnih podataka o … činjenicama koje su od uticaja na utvrđivanje iznosa obaveza' (čl. 210 st. 1) -/
  falseOrMissingData : Bool
  /-- 'u namjeri da on ili ko drugi izbjegne plaćanje' (čl. 216 st. 1) -/
  intent : Bool
  /-- The payment was in fact avoided: 'Ko izbjegne da plati' (čl. 210 st. 1). -/
  evaded : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool

/-- What čl. 216 counts: customs duty and the other charges paid at import. -/
def dutiable (s : Case) : Nat := s.customsDuty + s.importTax

/-- What čl. 210 counts: the taxes. -/
def taxes (s : Case) : Nat := s.importTax + s.inlandTax

/-- One to ten years. -/
def bandFraud2 (s : Case) (m : Nat) : Prop := (if s.mitigated then 3 else 12) ≤ m ∧ m ≤ 120

/-- At least three years. -/
def bandFraud3 (s : Case) (m : Nat) : Prop := (if s.mitigated then 12 else 36) ≤ m ∧ m ≤ 240

/-- Six months to five years. -/
def bandEvasion1 (s : Case) (m : Nat) : Prop := (if s.mitigated then 1 else 6) ≤ m ∧ m ≤ 60

/-- One to ten years. -/
def bandEvasion3 (s : Case) (m : Nat) : Prop := (if s.mitigated then 3 else 12) ≤ m ∧ m ≤ 120

/-- Čl. 216 st. 3: over 80.000 KM the graver form applies. -/
def graverFraud : Exception Case := { source := kzSource "čl. 216 st. 3", holds := fun s => 80000 < dutiable s }

/-- Čl. 210 st. 3: over 50.000 KM the graver form applies. -/
def graverEvasion : Exception Case := { source := kzSource "čl. 210 st. 3", holds := fun s => 50000 < taxes s }

/-- Čl. 210 st. 4: over 200.000 KM the gravest form applies. -/
def gravestEvasion : Exception Case := { source := kzSource "čl. 210 st. 4", holds := fun s => 200000 < taxes s }

/-- Čl. 216 st. 2: 'Ako obaveza iz stava 1. ovog člana prelazi iznos od 20.000 KM, učinilac će se kazniti kaznom zatvora od jedne do deset godina', with the conditions of st. 1 quoted above. -/
def fraud2 : Norm Case Nat :=
  { source := kzSource "čl. 216 st. 1, 2"
    scope := fun s => s.forgedPaper = true ∧ s.intent = true ∧ 20000 < dutiable s
    exceptions := [graverFraud]
    deontic := .permission bandFraud2 }

/-- Čl. 210 st. 1: evasion by false or missing data of taxes over 10.000 KM, 'kaznom zatvora od šest mjeseci do pet godina'. -/
def evasion1 : Norm Case Nat :=
  { source := kzSource "čl. 210 st. 1"
    scope := fun s => s.falseOrMissingData = true ∧ s.evaded = true ∧ 10000 < taxes s
    exceptions := [graverEvasion]
    deontic := .duty bandEvasion1 }

/-- Witness: an importer hands the customs office a forged invoice with too low a price and so does not pay 30.000 KM of VAT. -/
def witness : Case :=
  { importTax := 30000, customsDuty := 0, inlandTax := 0, forgedPaper := true, falseOrMissingData := true, intent := true, evaded := true, mitigated := false }

/-- Čl. 216 only: the charge avoided is customs duty. -/
def customsOnly : Case := { witness with importTax := 0, customsDuty := 30000 }

/-- Čl. 210 only: a trader inside the country gives false data in a VAT return. -/
def inland : Case := { witness with importTax := 0, inlandTax := 30000, forgedPaper := false }

/-- The witness in words: an importer submits a forged invoice to the customs office with the intent not to pay, and does not pay, 30.000 KM of VAT due at the import. The false document at the customs is čl. 216 st. 2 (over
20.000 KM: one to ten years); the tax evaded by false data is čl. 210 st. 1 (over 10.000 and not over 50.000 KM: six months to five years). Eight years are allowed by the first and above the ceiling of the second. One act, no clause
on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict fraud2 evasion1 :=
  ⟨witness, ⟨by simp [Norm.applies, fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland], by simp [Norm.applies, fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland], 96, by simp [fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland], by simp [fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := customsOnly) (by simp [fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]) (by simp [fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]))
      (not_moreSpecific_of (t := inland) (by simp [fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]) (by simp [fraud2, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Over 80.000 KM -/

/-- Čl. 216 st. 3: 'Ako obaveza iz stava 1. ovog člana prelazi iznos od 80.000 KM, učinilac će se kazniti kaznom zatvora najmanje tri godine.' -/
def fraud3 : Norm Case Nat :=
  { source := kzSource "čl. 216 st. 1, 3"
    scope := fun s => s.forgedPaper = true ∧ s.intent = true ∧ 80000 < dutiable s
    deontic := .permission bandFraud3 }

/-- Čl. 210 st. 3: the evasion of st. 1 where the amount 'prelazi 50.000 KM', 'kaznom zatvora od jedne do deset godina'. -/
def evasion3 : Norm Case Nat :=
  { source := kzSource "čl. 210 st. 1, 3"
    scope := fun s => s.falseOrMissingData = true ∧ s.evaded = true ∧ 50000 < taxes s
    exceptions := [gravestEvasion]
    deontic := .duty bandEvasion3 }

/-- The same importer with 100.000 KM of VAT: 15 years are allowed by čl. 216 st. 3 and above the ceiling of čl. 210 st. 3. -/
theorem conflict_large : GenuineConflict fraud3 evasion3 :=
  ⟨{ witness with importTax := 100000 }, ⟨by simp [Norm.applies, fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland], by simp [Norm.applies, fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland], 180, by simp [fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland], by simp [fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { customsOnly with customsDuty := 100000 }) (by simp [fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland]) (by simp [fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland]))
      (not_moreSpecific_of (t := { inland with inlandTax := 100000 }) (by simp [fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland]) (by simp [fraud3, evasion3, gravestEvasion, bandFraud3, bandEvasion3, dutiable, taxes, witness, customsOnly, inland]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The attempt, and the readings that settle the pair -/

/-- Čl. 210 st. 1 with its attempt (čl. 26 st. 1: punishable where three years or more can be imposed), so without the evasion. -/
def evasion1WithAttempt : Norm Case Nat :=
  { evasion1 with scope := fun s => s.falseOrMissingData = true ∧ 10000 < taxes s }

/-- With the attempt counted the conditions still cross: customs duty on one side, taxes inside the country on the other. -/
theorem conflict_if_attempt_counts : GenuineConflict fraud2 evasion1WithAttempt :=
  ⟨witness, ⟨by simp [Norm.applies, fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland], by simp [Norm.applies, fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland], 96, by simp [fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland], by simp [fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := customsOnly) (by simp [fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]) (by simp [fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]))
      (not_moreSpecific_of (t := inland) (by simp [fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]) (by simp [fraud2, evasion1WithAttempt, evasion1, graverFraud, graverEvasion, bandFraud2, bandEvasion1, dutiable, taxes, witness, customsOnly, inland]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A norm read on a part of its cases only: the situations `e` embeds. Source, conditions and content are the norm's own. -/
def onPart {S : Type} (e : S → Case) (n : Norm Case Nat) : Norm S Nat :=
  { source := n.source
    scope := fun s => n.scope (e s)
    exceptions := n.exceptions.map fun x => { source := x.source, holds := fun s => x.holds (e s) }
    deontic := match n.deontic with
      | .duty f => .duty fun s c => f (e s) c
      | .permission p => .permission fun s c => p (e s) c }

/-- Reading not taken: only completed evasions of import tax by false data are compared (`Bool`: a forged paper or another false statement). Čl. 216 st. 2 is then narrower and one to ten years prevail. -/
theorem settled_if_only_completed :
    Settled (onPart (fun x : Bool => { witness with forgedPaper := x }) fraud2) (onPart (fun x : Bool => { witness with forgedPaper := x }) evasion1) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; cases x <;> simp [onPart, fraud2, evasion1, dutiable, taxes, witness, customsOnly, inland], false, by simp [onPart, fraud2, evasion1, dutiable, taxes, witness, customsOnly, inland], by simp [onPart, fraud2, evasion1, dutiable, taxes, witness, customsOnly, inland]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: only forged papers for import tax are compared (`Bool`: was the tax evaded). Čl. 210 st. 1 is then narrower and the lighter band prevails. -/
theorem settled_if_only_forged :
    Settled (onPart (fun x : Bool => { witness with evaded := x }) evasion1) (onPart (fun x : Bool => { witness with evaded := x }) fraud2) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; cases x <;> simp [onPart, fraud2, evasion1, dutiable, taxes, witness, customsOnly, inland], false, by simp [onPart, fraud2, evasion1, dutiable, taxes, witness, customsOnly, inland], by simp [onPart, fraud2, evasion1, dutiable, taxes, witness, customsOnly, inland]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: the attempt of čl. 210 counts and only import tax is compared, whether evaded or not (`Bool × Bool`: a forged paper; the evasion). Čl. 216 st. 2 is then narrower. This is the main doubt on *lex specialis*. -/
theorem settled_if_attempt_and_only_import_tax :
    Settled (onPart (fun x : Bool × Bool => { witness with forgedPaper := x.1, evaded := x.2 }) fraud2)
      (onPart (fun x : Bool × Bool => { witness with forgedPaper := x.1, evaded := x.2 }) evasion1WithAttempt) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by intro x; simp [onPart, evasion1WithAttempt, taxes, witness], (false, true), by simp [onPart, evasion1WithAttempt, taxes, witness], by simp [onPart, fraud2]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 216 st. 2 if its 'dadžbine' were only the 'uvozne dažbine' of the customs law. -/
def fraud2CustomsTerm : Norm Case Nat :=
  { fraud2 with scope := fun s => s.forgedPaper = true ∧ s.intent = true ∧ 20000 < s.customsDuty }

theorem outside_216_if_customs_term : ¬ fraud2CustomsTerm.applies witness :=
  fun h => absurd h.1.2.2 (by decide)

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za
svako od tih krivičnih djela'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  months : Nat

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := fraud2.source, scope := fraud2.scope, exceptions := fraud2.exceptions
    deontic := .permission fun s f => f.first = true ∧ bandFraud2 s f.months }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := evasion1.source, scope := evasion1.scope, exceptions := evasion1.exceptions
    deontic := .duty fun s f => f.first = false → bandEvasion1 s f.months }

/-- On the reading not taken (two offences) nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3576
