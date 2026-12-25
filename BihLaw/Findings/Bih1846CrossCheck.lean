import BihLaw.Defeasible

/-!
# BIH-1846, cross-check (MH-1702)

Written from the claim and the corpus text, before the first module was opened.

Zakon o mirnom rješavanju radnih sporova (Službene novine Federacije BiH 49/21):

* čl. 8 st. 2: 'Mirovno vijeće formirano za teritoriju Federacije nadležno je za: kolektivne radne sporove koji proizlaze iz
  kolektivnih ugovora zaključenih za teritoriju Federacije ili područje dvaju ili više kantona, te za individualne i
  kolektivne radne sporove u kojima je jedna od strana federalni organ uprave, federalna upravna organizacija, javna
  ustanova, javno preduzeće, privredno društvo i drugo pravno lice čiji je osnivač Federacija.'
* čl. 8 st. 3: 'Mirovno vijeće formirano za područje kantona nadležno je za: kolektivne radne sporove koji proizlaze iz
  kolektivnih ugovora zaključenih za područje jednog kantona, te za individualne i kolektivne radne sporove u kojima je
  jedna od strana poslodavac čije je sjedište na području tog kantona.'

Each paragraph has two limbs joined by 'te': the agreement the dispute comes from, and who a party is. Neither has a
priority clause between the limbs or the paragraphs. Čl. 2 tač. b makes the parties of a collective dispute the
participants in collective bargaining 'i drugi subjekti kolektivnih prava', tač. f includes disputes on the application of
an agreement, and čl. 8 st. 3 itself speaks of collective disputes in which an employer is a party.
-/

namespace BihLaw.Findings.Bih1846CrossCheck

open BihLaw

/-- One of the ten cantons. -/
abbrev Canton := Fin 10

/-- The area for which the collective agreement was concluded (čl. 8 st. 2 and 3; Zakon o radu čl. 137). -/
inductive Area where
  | federation
  | severalCantons
  | oneCanton (c : Canton)
  /-- An agreement with a single employer ('pojedinačni'), concluded for no territory. -/
  | singleEmployer
  deriving DecidableEq, Repr

/-- A labour dispute that is to be conciliated before a conciliation council (čl. 6 st. 3, čl. 7 st. 3). -/
structure Dispute where
  /-- A collective dispute (čl. 2 tač. f); otherwise an individual one (tač. e). -/
  collective : Bool
  /-- The collective agreement the dispute arises from, if it arises from one. -/
  agreement : Option Area
  /-- A party is a federal administrative body or organisation, or a legal person founded by the Federation. -/
  federalParty : Bool
  /-- The canton of the seat of the employer who is a party, if an employer is a party. -/
  employerSeat : Option Canton
  deriving DecidableEq, Repr

/-- Čl. 8 st. 1: the council is formed for the territory of the Federation or for the area of a canton. The conduct is the
council before which the dispute is conciliated: one council, one agreement signed by 'mirovno vijeće koje je učestvovalo
u postupku' (čl. 17 st. 2). -/
inductive Council where
  | federation
  | canton (c : Canton)
  deriving DecidableEq, Repr

def actTitle : String := "Zakon o mirnom rješavanju radnih sporova"

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := actTitle
    gazette := "Službene novine Federacije BiH 49/21", article := article }

/-- Čl. 1 st. 1: 'ako drugim zakonom nije drugačije određeno'. The clause gives way to other laws, never to a paragraph
of the same law. -/
def OtherLaw (s : Source) : Prop := s.rank = .law ∧ s.act ≠ actTitle

/-- Čl. 8 st. 2. Conditions: a collective dispute from an agreement concluded for the Federation or for two or more
cantons; or any dispute with a federal body or a legal person founded by the Federation as a party. -/
def federalCouncil : Norm Dispute Council :=
  { source := src "čl. 8 st. 2"
    enacted := 20210701
    scope := fun s =>
      (s.collective = true ∧ (s.agreement = some .federation ∨ s.agreement = some .severalCantons)) ∨
        s.federalParty = true
    yields := OtherLaw
    deontic := .duty fun _ c => c = .federation }

/-- Čl. 8 st. 3. Conditions: a collective dispute from an agreement concluded for one canton; or any dispute in which an
employer seated in a canton is a party. The competent council is that canton's. -/
def cantonalCouncil : Norm Dispute Council :=
  { source := src "čl. 8 st. 3"
    enacted := 20210701
    scope := fun s => (s.collective = true ∧ ∃ k, s.agreement = some (.oneCanton k)) ∨ ∃ k, s.employerSeat = some k
    yields := OtherLaw
    deontic := .duty fun s c => ∃ k, c = .canton k ∧
      ((s.collective = true ∧ s.agreement = some (.oneCanton k)) ∨ s.employerSeat = some k) }

/-- Wherever both paragraphs govern, they name different councils. -/
theorem collide_of_both (s : Dispute) (ha : federalCouncil.scope s) (hb : cantonalCouncil.scope s) :
    Collide federalCouncil cantonalCouncil s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb, ?_⟩
  rintro c ⟨hf, k, hk, _⟩
  have hf' : c = Council.federation := hf
  rw [hf'] at hk
  cases hk

/-- The dispute of the claim: collective, from an agreement for the Federation, with an employer seated in a canton that
the Federation did not found. -/
def witness : Dispute := ⟨true, some .federation, false, some 0⟩

/-- A dispute only st. 2 governs: from an agreement for the Federation, no employer a party (union and association). -/
def onlyFederal : Dispute := ⟨true, some .federation, false, none⟩

/-- A dispute only st. 3 governs: a worker and a private employer. -/
def onlyCantonal : Dispute := ⟨false, none, false, some 0⟩

theorem federal_not_special : ¬ MoreSpecific federalCouncil cantonalCouncil :=
  not_moreSpecific_of (t := onlyFederal) (by simp [federalCouncil, onlyFederal]) (by simp [cantonalCouncil, onlyFederal])

theorem cantonal_not_special : ¬ MoreSpecific cantonalCouncil federalCouncil :=
  not_moreSpecific_of (t := onlyCantonal) (by simp [cantonalCouncil, onlyCantonal]) (by simp [federalCouncil, onlyCantonal])

/-- One act, crossing conditions, and čl. 1 st. 1 yields only to other laws: no rule decides. -/
theorem unsettled : ¬ Settled federalCouncil cantonalCouncil ∧ ¬ Settled cantonalCouncil federalCouncil := by
  constructor
  · rintro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact federal_not_special hp.2.2
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => exact hp.elim (fun h => h.2 rfl) (fun h => h.1)
  · rintro ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact cantonal_not_special hp.2.2
    | posterior => exact hp.2.2.1 rfl
    | superior => cases hr
    | express => exact hp.elim (fun h => h.2 rfl) (fun h => h.1)

/-- Witness: a union and an employer seated in a canton, not founded by the Federation, dispute the application of an
agreement concluded for the territory of the Federation. By its origin the dispute belongs to the council for the
Federation (st. 2, first limb); by the employer's seat to the council for the canton (st. 3, second limb). -/
theorem conflict : GenuineConflict federalCouncil cantonalCouncil :=
  ⟨witness, collide_of_both witness (by simp [federalCouncil, witness]) (by simp [cantonalCouncil, witness]), unsettled⟩

/-- The same collision reaches the second limb of st. 2: an individual dispute with an employer the Federation founded,
which also has its seat in some canton. -/
theorem conflict_federal_employer :
    GenuineConflictAt federalCouncil cantonalCouncil ⟨false, none, true, some 0⟩ :=
  ⟨collide_of_both _ (by simp [federalCouncil]) (by simp [cantonalCouncil]), unsettled⟩

end BihLaw.Findings.Bih1846CrossCheck
