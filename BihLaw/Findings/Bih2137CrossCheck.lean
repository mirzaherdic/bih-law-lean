import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2137, cross-check (MH-2676)

Second formalization, written without reading `BihLaw.Findings.Bih2137` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the texts in `corpus/`.

* Kanton Sarajevo, Zakon o socijalnoj zaštiti … (ZSZ), čl. 173 st. 1: "Novčanom kaznom u iznosu od 2.000,00 do 15.000,00 KM
  kaznit će se za prekršaj ustanova odnosno subjekt, ako: … 9) protivno zakonu otpočne sa radom i obavlja djelatnost, prije
  nego što kantonalni organ uprave nadležan za poslove socijalne i dječije zaštite utvrdi da su ispunjeni uslovi za početak
  rada i obavljanje djelatnosti". The amounts are from 28/18 čl. 27.
* FBiH Zakon o prekršajima (ZoP), čl. 22 st. 5: "Za prekršaj propisan zakonom novčana kazna može se propisati za fizičko lice
  do 10.000,00 KM, za odgovornu osobu u pravnom licu do 20.000,00 KM, a za pravno lice do 200.000,00 KM."

**Readings.**

* *'Ustanova odnosno subjekt'.* The ZSZ does not define 'subjekt' and uses it only here. An institution is a legal person
  (FBiH Zakon o osnovama socijalne zaštite, ZOSZ, čl. 3 st. 2). ZOSZ čl. 4, which applies through ZSZ čl. 2, names who else
  carries on the activity: "humanitarne organizacije, udruženja građana, vjerske zajednice i organizacije koje oni osnivaju,
  građanin pojedinac i strana fizička ili pravna lica". So 'subjekt' beside 'ustanova' is read as each of these, natural
  persons included. The article has no other range for them. The narrow reading (legal persons only) is the control
  `no_conflict_if_legal_persons_only`.
* *The responsible person* of st. 2 has a range of its own (1.000 to 3.000 KM) and is no offender under st. 1.
* *Craftsmen.* ZoP čl. 22 st. 6 lets a law fine "osoba koja obavlja samostalnu poslovnu djelatnost - obrt" up to 20.000 KM: a
  natural person too, but with a rule of its own, written as an exception of st. 5.
* *Law or bylaw.* St. 5 is about a misdemeanour laid down by a law ('propisan zakonom'); ZSZ is one. St. 7 is about decrees.
* *The multiple amounts* of ZoP čl. 22 st. 2 are for taxes, customs, finance, environment, concessions and labour: not here.
* *For whom the limit is.* 'Može se propisati' speaks to the legislator, but čl. 12 st. 2 binds the cantons to these limits and
  čl. 113 st. 2 ("U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon")
  tells whoever applies the laws to apply this one. The other reading is `no_conflict_if_legislator_only`.
* Mitigation (ZoP čl. 19) lowers a floor and lifts no ceiling, so it does not matter for a fine above 10.000 KM.

**Priority.** The two laws are of different legal orders and neither yields in its own text. Čl. 113 st. 2 names the norm to
apply; under the method that makes the cantonal range unlawful above the limit and settles nothing
(`docs/method/conflicts--fines-and-penalties.md`).
-/

namespace BihLaw.Findings.Bih2137CrossCheck

open BihLaw BihLaw.Patterns

def zsz (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25",
    article }

def zop (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Who carries on the activity: the institutions of ZOSZ čl. 3 and the others of ZOSZ čl. 4. -/
inductive Performer where
  /-- 'ustanova socijalne zaštite', a legal person (ZOSZ čl. 3 st. 2) -/
  | institution
  /-- humanitarian organisation, association, religious community, an organisation they found, foreign legal person -/
  | otherLegalPerson
  /-- 'građanin pojedinac' -/
  | citizen
  /-- 'strana fizička … lica' -/
  | foreignNaturalPerson
  deriving Repr, DecidableEq

def Performer.natural : Performer → Bool
  | .citizen | .foreignNaturalPerson => true
  | _ => false

/-- One misdemeanour for which a fine is imposed on the one who carried on the activity.

* `startedAndWorks`: 'otpočne sa radom i obavlja djelatnost' of social protection (both).
* `contraryToLaw`: 'protivno zakonu'.
* `conditionsEstablished`: the cantonal authority had established that the conditions are met.
* `culpable`: the act is unlawful and culpable, negligence being enough (ZoP čl. 2 st. 2, 3 and 5).
* `craft`: the offender carries on 'samostalna poslovna djelatnost - obrt' (ZoP čl. 22 st. 6).
* `committedOn`: `YYYYMMDD`. -/
structure Case where
  performer : Performer
  startedAndWorks : Bool
  contraryToLaw : Bool
  conditionsEstablished : Bool
  culpable : Bool
  craft : Bool
  committedOn : Nat
  deriving Repr, DecidableEq

/-- The misdemeanour of ZSZ čl. 173 st. 1 tač. 9, since the amounts of 28/18 are in force (13 July 2018). -/
def Case.Item9 (k : Case) : Prop :=
  k.startedAndWorks = true ∧ k.contraryToLaw = true ∧ k.conditionsEstablished = false ∧ k.culpable = true ∧
    20180713 ≤ k.committedOn

/-- ZSZ čl. 173 st. 1 tač. 9: any fine from 2.000 to 15.000 KM may be imposed on the 'ustanova odnosno subjekt', whoever of
ZOSZ čl. 3 and 4 that is. -/
def cantonalRange : Norm Case (Qty .fening) :=
  { source := zsz "čl. 173 st. 1 tač. 9"
    enacted := 20180713
    scope := fun k => k.Item9
    deontic := .permission fun _ c => km 2000 ≤ c ∧ c ≤ km 15000 }

/-- ZoP čl. 22 st. 6: a craftsman may be fined up to 20.000 KM. -/
def craftsman : Exception Case :=
  { source := zop "čl. 22 st. 6", holds := fun k => k.craft = true }

/-- ZoP čl. 22 st. 5 with čl. 12 st. 2 and čl. 113 st. 2: for a misdemeanour laid down by a law, no fine over 10.000 KM for a
natural person. In force since 14 August 2014 (čl. 114). -/
def atMost10000 : Norm Case (Qty .fening) :=
  { source := zop "čl. 22 st. 5; čl. 12 st. 2; čl. 113 st. 2"
    enacted := 20140814
    scope := fun k => k.performer.natural = true ∧ k.culpable = true ∧ 20140814 ≤ k.committedOn
    exceptions := [craftsman]
    deontic := atMost fun _ => km 10000 }

theorem unsettled : ¬ Settled cantonalRange atMost10000 ∧ ¬ Settled atMost10000 cantonalRange :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Every natural person, not a craftsman, who commits the misdemeanour is in the collision. -/
theorem conflict_each {k : Case} (h9 : k.Item9) (hn : k.performer.natural = true) (hc : k.craft = false) :
    GenuineConflictAt cantonalRange atMost10000 k := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h9,
    ⟨⟨hn, h9.2.2.2.1, Nat.le_trans (by decide) h9.2.2.2.2⟩, ?_⟩, km 12000,
    (by decide : km 2000 ≤ km 12000 ∧ km 12000 ≤ km 15000), (by decide : ¬ km 12000 ≤ km 10000)⟩, unsettled⟩
  intro e he hh
  simp only [atMost10000, List.mem_singleton] at he
  subst he
  have h' : k.craft = true := hh
  rw [hc] at h'
  cases h'

/-- A citizen who in September 2026 opens and runs a home for old persons in Sarajevo, before the Ministry has established
that the conditions are met, and is no craftsman. -/
def witness : Case :=
  { performer := .citizen, startedAndWorks := true, contraryToLaw := true, conditionsEstablished := false,
    culpable := true, craft := false, committedOn := 20260901 }

/-- In the witness the canton's range allows a fine of 12.000 KM, and ZoP čl. 22 st. 5 none over 10.000 KM, because the
offender is a natural person. -/
theorem conflict : GenuineConflict cantonalRange atMost10000 :=
  ⟨witness, conflict_each ⟨rfl, rfl, rfl, rfl, by decide⟩ rfl rfl⟩

/-! ## Controls -/

/-- A craftsman is outside: the exception of st. 6 takes the case, and 15.000 KM is under its 20.000 KM. -/
theorem no_collision_for_craftsman {k : Case} (h : k.craft = true) : ¬ GenuineConflictAt cantonalRange atMost10000 k :=
  not_genuine_of_defeated (Or.inr ⟨craftsman, List.mem_singleton.2 rfl, h⟩)

/-- The reading not taken: 'subjekt' means legal persons only. -/
def cantonalRangeLegalOnly : Norm Case (Qty .fening) :=
  { cantonalRange with scope := fun k => k.Item9 ∧ k.performer.natural = false }

/-- Then no case falls under both norms. -/
theorem no_conflict_if_legal_persons_only : ¬ GenuineConflict cantonalRangeLegalOnly atMost10000 := by
  intro ⟨k, ⟨ha, hb, _⟩, _⟩
  have h₁ : k.performer.natural = false := ha.1.2
  have h₂ : k.performer.natural = true := hb.1.1
  rw [h₁] at h₂
  cases h₂

/-- The other reading not taken: čl. 22 st. 5 limits only the body that lays a fine down, so for the one who sentences it
forbids no amount. -/
def legislatorOnly : Norm Case (Qty .fening) :=
  { atMost10000 with deontic := .duty fun _ _ => True }

theorem no_conflict_if_legislator_only : ¬ GenuineConflict cantonalRange legislatorOnly :=
  fun ⟨_, ⟨_, _, _, _, hn⟩, _⟩ => hn trivial

end BihLaw.Findings.Bih2137CrossCheck
