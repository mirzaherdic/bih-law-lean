import BihLaw.Patterns.Numeric

/-!
# BIH-2402, blind cross-check (MH-2209)

Written from the claim and the corpus text, before the first formalization was opened.

* Zakon o PDV čl. 70 st. 3: 'UIO može propisima izdatim u skladu s ovim zakonom propisati da svako fizičko lice koje krši odredbe propisa podliježe
  novčanoj kazni do 3.000 KM, da odgovorno lice u pravnom licu podliježe novčanoj kazni do 5.000 KM i da svako pravno lice podliježe novčanoj kazni do
  10.000 KM.' By čl. 71 st. 14 'UIO' there is also its Governing Board (Upravni odbor). Words of 9/05, never amended.
* Zakon o prekršajima BiH čl. 4: 'Prekršaji se propisuju zakonima Bosne i Hercegovine i odlukama Vijeća ministara Bosne i Hercegovine (u daljnjem
  tekstu: zakoni i drugi propisi Bosne i Hercegovine).' The bracket closes the list: the 'drugi propis' of čl. 1, 2 and 19 is a decision of the Council
  of Ministers. No exception in the law; its final articles (čl. 48, 49) repeal only the law of 20/04.
* The fine of čl. 70 st. 3 is one for a misdemeanour: a sanction laid down for the breach of a rule on financial operations (čl. 2 st. 1), and the
  rulebook made under it heads its fines 'Prekršaji' (čl. 132).

The VAT law is the earlier and special law, the misdemeanour law the later and general one; neither has a clause on the other.
-/

namespace BihLaw.Findings.Bih2402CrossCheck

open BihLaw BihLaw.Patterns

/-- The offender for whom a fine is laid down. -/
inductive Offender where
  | natural
  | responsible
  | legal
  deriving DecidableEq, Repr

/-- The rule whose breach is to be a misdemeanour of BiH. -/
inductive Rule where
  /-- 'odredbe propisa' issued by the Authority or its Governing Board under the VAT law (čl. 71 st. 9 and 14) -/
  | vatRegulation
  /-- any other rule of BiH -/
  | other
  deriving DecidableEq, Repr

/-- A misdemeanour of BiH to be laid down. -/
structure Case where
  rule : Rule
  offender : Offender
  deriving DecidableEq, Repr

/-- The act that lays it down. -/
inductive Instrument where
  | law
  /-- 'odluka Vijeća ministara' -/
  | councilDecision
  /-- a regulation of the Indirect Taxation Authority or its Governing Board under the VAT law -/
  | authorityRegulation
  | otherRegulation
  deriving DecidableEq, Repr

structure Prescription where
  instrument : Instrument
  /-- the highest fine laid down -/
  maxFine : Qty .fening
  deriving DecidableEq

def vatLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost"
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25"
    article := "čl. 70 st. 3" }

def misdemeanourLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20"
    article := "čl. 4" }

/-- The limits of čl. 70 st. 3. -/
def limit : Offender → Qty .fening
  | .natural => km 3000
  | .responsible => km 5000
  | .legal => km 10000

/-- Čl. 70 st. 3: for a breach of its VAT regulations the Authority may lay a fine down by such a regulation, up to the limit. -/
def authorityMay : Norm Case Prescription where
  source := vatLaw
  enacted := 20050311
  scope s := s.rule = .vatRegulation
  deontic := .permission fun s p => p.instrument = .authorityRegulation ∧ p.maxFine ≤ limit s.offender

/-- Čl. 4: every misdemeanour of BiH is laid down by a law or by a decision of the Council of Ministers. In force on 12. 6. 2007 (41/07 of
4. 6. 2007, čl. 49), never amended. -/
def onlyLawOrCouncil : Norm Case Prescription where
  source := misdemeanourLaw
  enacted := 20070612
  scope _ := True
  deontic := .duty fun _ p => p.instrument = .law ∨ p.instrument = .councilDecision

theorem special : PrevailsBy .specialis authorityMay onlyLawOrCouncil :=
  ⟨rfl, rfl, fun _ _ => trivial, ⟨.other, .legal⟩, trivial, by simp [authorityMay]⟩

theorem later : PrevailsBy .posterior onlyLawOrCouncil authorityMay := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [onlyLawOrCouncil, authorityMay, vatLaw, misdemeanourLaw]

/-- The collision arises for every offender. -/
theorem conflict_each {s : Case} (h : s.rule = .vatRegulation) : GenuineConflictAt authorityMay onlyLawOrCouncil s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial,
    ⟨.authorityRegulation, limit s.offender⟩, ⟨rfl, Nat.le_refl _⟩, ?_⟩, unsettled_specialis_posterior special later⟩
  intro hd
  rcases hd with hd | hd <;> cases hd

/-- Witness: the Authority's VAT rulebook lays down a fine of up to 10.000 KM for a legal person that breaches it, as čl. 132 st. 1 does. Čl. 70 st. 3
allows that; čl. 4 leaves misdemeanours to laws and to decisions of the Council of Ministers. The special law is the earlier one. -/
theorem conflict : GenuineConflict authorityMay onlyLawOrCouncil :=
  ⟨⟨.vatRegulation, .legal⟩, conflict_each rfl⟩

/-! ## Controls -/

/-- Čl. 4 with regulations made under an express authority in a law admitted. -/
def repaired : Norm Case Prescription :=
  { onlyLawOrCouncil with
    deontic := .duty fun s p => p.instrument = .law ∨ p.instrument = .councilDecision ∨
      (s.rule = .vatRegulation ∧ p.instrument = .authorityRegulation) }

theorem no_conflict_repaired : ¬ GenuineConflict authorityMay repaired := by
  intro ⟨_, hc, _⟩
  obtain ⟨ha, _, _, hp, hn⟩ := hc
  exact hn (Or.inr (Or.inr ⟨ha.1, hp.1⟩))

/-- The other reading: čl. 70 st. 3 itself, a law, lays the misdemeanour down ('koje krši odredbe propisa', with the highest fines) and the regulation
only gives the detail. Then what the Authority does is no laying down by an instrument of its own, and čl. 4 is met. Not adopted: the paragraph says
that the Authority 'može … propisati' the liability, so without a regulation no one is liable. -/
def lawLaysDown : Norm Case Prescription :=
  { authorityMay with deontic := .permission fun s p => p.instrument = .law ∧ p.maxFine ≤ limit s.offender }

theorem no_conflict_if_law_lays_down : ¬ GenuineConflict lawLaysDown onlyLawOrCouncil := by
  intro ⟨_, hc, _⟩
  obtain ⟨_, _, _, hp, hn⟩ := hc
  exact hn (Or.inl hp.1)

end BihLaw.Findings.Bih2402CrossCheck
