import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2547 (rejected): a farmer who does not deliver the data for registering an insured person, 250 to 400 KM (FBiH Zakon o zdravstvenom osiguranju čl. 114 tač. 2) vs a self-insured person who does not file the application for insurance, 1.500 to 20.000 KM (FBiH law on the unified system of contributions čl. 31 st. 1)

Formalized in MH-1894.

**"ZZO"**: Zakon o zdravstvenom osiguranju, Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22 (30/97 published 25. 12. 1997, in force on the
eighth day, čl. 129).
* čl. 114: 'Novčanom kaznom u iznosu od 250 do 400 KM kaznit će se za prekršaj zemljoradnik, odnosno zemljoradničko domaćinstvo: … 2. ako ne dostavi nadležnom
  pravnom licu podatke u vezi sa prijavom i odjavom osiguranog lica, radi ostvarivanja prava i obaveza iz obaveznog zdravstvenog osiguranja. (član 54.)' Never amended.
* čl. 54 st. 1 as 30/97 wrote it (the gazette pages posted by the Ministry of Health): 'Sva fizička i pravna lica obavezna su dostaviti kantonalnom zavodu osiguranja
  sve podatke u vezi s prijavom i odjavom osiguranog lica, …'
* čl. 54 st. 1 since 48/11: 'Obveznici uplate doprinosa dužni su podnijeti nadležnom uredu Porezne uprave Federacije Bosne i Hercegovine obrasce propisane Zakonom o
  jedinstvenoj registraciji …'
* čl. 95 st. 1: 'Kantonalni zavodi osiguranja i Federalni zavod osiguranja i reosiguranja su pravna lica …'
* čl. 115 st. 1 (others than farmers): the same omission, towards the 'nadležnom kantonalnom zavodu osiguranju', '(član 54.)'.

**"ZJS"**: Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa, Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21.
* čl. 31 st. 1: 'Novčanom kaznom u iznosu od 1.500,00 KM do 20.000,00 KM kaznit će se za prekršaj osiguranik koji je sam za sebe obveznik uplate doprinosa ako: 1)
  ne podnese prijavu na osiguranje ili je podnese po isteku propisanog roka …' The application goes to the Tax Administration (čl. 10, 14). Amounts from 86/15 (in
  force 7. 11. 2015). St. 2: voluntary payers are not fined.

**What 'nadležno pravno lice' means: the cantonal institute.** (1) Čl. 114 was written when čl. 54 sent the data to that institute, repeats its words and cites it.
(2) The law itself calls the institutes 'pravna lica' (čl. 95 st. 1). (3) Čl. 115 names the institute for the same omission of everyone else. (4) The Tax
Administration is no legal person of that law but a 'Federalna uprava u sastavu Ministarstva' (Zakon o Poreznoj upravi čl. 4 st. 1), and 48/11, which sent the application there,
left čl. 114 as it was. A rule that fines is not stretched to an addressee it does not name (Zakon o prekršajima čl. 2 st. 1 and 2). So čl. 114 tač. 2 fines data
withheld from the institute, čl. 31 an application not filed with the Tax Administration: two omissions, no fine governed by both ranges (`no_collision`). Since 48/11 no
article read orders a farmer to give the institute those data, so čl. 114 tač. 2 is left without its duty; that is a remainder of the old text, not a clash.

**If the words did mean the Tax Administration** (`Reading.taxAdministration`), the ranges would collide (`collide_if_tax`), but the ZJS would prevail
(`settled_if_tax`): it is later, and čl. 114 is not strictly narrower, since it also fines the household and data on its other members (čl. 86 st. 1 tač. 11: the head of the
household pays for them too), whom čl. 31 ('sam za sebe') does not name. Only if čl. 114 were in addition cut down to the farmer's own application would it be the
special rule, and the pair open (`unsettled_if_tax_and_own_only`). That takes two readings against the words at once.
-/

namespace BihLaw.Findings.Bih2547

open BihLaw BihLaw.Patterns

abbrev Fine := Qty .fening

/-- What 'nadležno pravno lice' of ZZO čl. 114 tač. 2 is. -/
inductive Reading where
  | cantonalInstitute
  | taxAdministration
  deriving DecidableEq, Repr

/-- Where the data or the application was to go. -/
inductive Addressee where
  | cantonalInstitute
  | taxAdministration
  deriving DecidableEq, Repr

inductive Offender where
  /-- a farmer who pays their own contributions -/
  | farmer
  /-- 'zemljoradničko domaćinstvo' -/
  | household
  /-- another insured person who pays their own contributions -/
  | otherSelfInsured
  deriving DecidableEq, Repr

/-- One omission: data or an application on an insured person not delivered to one addressee. -/
structure Omission where
  offender : Offender
  addressee : Addressee
  /-- the insured person is the offender (otherwise a member of the household) -/
  own : Bool
  /-- 'dobrovoljni obveznik uplate doprinosa' -/
  voluntary : Bool
  deriving Repr

def Reading.addressee : Reading → Addressee
  | .cantonalInstitute => .cantonalInstitute
  | .taxAdministration => .taxAdministration

/-- ZZO čl. 114 tač. 2 (quoted above). Conditions: a farmer or a farming household, data on an insured person not delivered to the 'nadležno pravno lice'.
Compliant: a fine of 250 to 400 KM. In force 2. 1. 1998. -/
def health (r : Reading) : Norm Omission Fine :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
        gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := "čl. 114 tač. 2" }
    enacted := 19980102
    scope := fun s => (s.offender = .farmer ∨ s.offender = .household) ∧ s.addressee = r.addressee
    deontic := within (fun _ => km 250) (fun _ => km 400) }

def zjsSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article }

/-- ZJS čl. 31 st. 1 tač. 1 (quoted above). Conditions: an insured person who pays their own contributions does not file their application with the Tax
Administration. Exception: st. 2. Compliant: a fine of 1.500 to 20.000 KM. -/
def contributions : Norm Omission Fine :=
  { source := zjsSource "čl. 31 st. 1 tač. 1"
    enacted := 20151107
    scope := fun s => s.offender ≠ .household ∧ s.own = true ∧ s.addressee = .taxAdministration
    exceptions := [{ source := zjsSource "čl. 31 st. 2", holds := fun s => s.voluntary = true }]
    deontic := within (fun _ => km 1500) (fun _ => km 20000) }

/-- No omission falls under both articles: one is towards the institute, the other towards the Tax Administration. -/
theorem no_collision (s : Omission) : ¬ Collide (health .cantonalInstitute) contributions s :=
  fun h => Addressee.noConfusion (h.1.1.2.symm.trans h.2.1.1.2.2)

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict (health .cantonalInstitute) contributions :=
  not_genuine_of_no_collide no_collision

/-! ## If 'nadležno pravno lice' were the Tax Administration -/

/-- A farmer who does not file their own application with the Tax Administration. -/
def farmer : Omission := { offender := .farmer, addressee := .taxAdministration, own := true, voluntary := false }

theorem collide_if_tax : Collide (health .taxAdministration) contributions farmer := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩, ⟨⟨by decide, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he h
    have he' := List.mem_singleton.mp he
    subst he'
    exact Bool.false_ne_true h
  · exact (clash_within_iff _ _ _ _ _).2 (Or.inl (by decide))

theorem later_contributions (r : Reading) : PrevailsBy .posterior contributions (health r) :=
  ⟨rfl, rfl, by simp [contributions, health, zjsSource], (by decide : 0 < 19980102), (by decide : 19980102 < 20151107)⟩

/-- Čl. 114 also fines the household; čl. 31 also other self-insured persons. -/
theorem not_special (r : Reading) : ¬ MoreSpecific (health r) contributions ∧ ¬ MoreSpecific contributions (health r) :=
  ⟨not_moreSpecific_of (t := { farmer with offender := .household, addressee := r.addressee }) ⟨Or.inr rfl, rfl⟩ (fun h => h.1 rfl),
    not_moreSpecific_of (t := { farmer with offender := .otherSelfInsured }) ⟨by decide, rfl, rfl⟩
      (fun h => h.1.elim (fun e => Offender.noConfusion e) (fun e => Offender.noConfusion e))⟩

/-- On that reading the later law prevails: still no defect. -/
theorem settled_if_tax : Settled contributions (health .taxAdministration) := by
  refine ⟨⟨.posterior, rfl, later_contributions _⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (not_special _).1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by simp [Rank.Above, contributions, health, zjsSource])
    · exact Jurisdiction.noConfusion h.1
    · exact h

theorem not_genuine_if_tax : ¬ GenuineConflict (health .taxAdministration) contributions :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled_if_tax) h

/-- Čl. 114 on the Tax Administration reading and cut down to the farmer's own application, which its words do not do. -/
def healthOwnOnly : Norm Omission Fine :=
  { health .taxAdministration with scope := fun s => s.offender = .farmer ∧ s.own = true ∧ s.addressee = .taxAdministration }

/-- Only then does *lex specialis* point back to the health insurance law. -/
theorem unsettled_if_tax_and_own_only : ¬ Settled healthOwnOnly contributions ∧ ¬ Settled contributions healthOwnOnly := by
  refine unsettled_specialis_posterior ⟨rfl, rfl, ?_, { farmer with offender := .otherSelfInsured }, ⟨by decide, rfl, rfl⟩,
    fun h => Offender.noConfusion h.1⟩ (later_contributions .taxAdministration)
  intro t ht
  refine ⟨?_, ht.2.1, ht.2.2⟩
  rw [ht.1]
  decide

end BihLaw.Findings.Bih2547
