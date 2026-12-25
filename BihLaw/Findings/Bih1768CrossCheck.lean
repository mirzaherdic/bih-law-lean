import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1768, cross-check (MH-1582)

Second formalization, written without reading `BihLaw.Findings.Bih1768` or the finding's explanation
(docs/method/cross-check.md). Written from the claim and the text in `corpus/canton-tuzlanski/zakon-o-obrazovanju-odraslih/` and `corpus/fbih/zakon-o-prekrsajima/`.

**The cantonal law.** Закон о образовању одраслих (Službene novine Tuzlanskog kantona 9/15, 5/22):

* čl. 58 st. 1: "Novčanom kaznom u iznosu od 2.000 do 10.000 KM kaznit će se za prekršaj organizator naobrazbe odraslih, ako:"
  and points a) to e).
* čl. 58 st. 3: "Za prekršaje iz stavka (1) ovog članka organizatoru naobrazbe odraslih izriče se zaštitna mjera trajne
  zabrane izvođenja programa naobrazbe odraslih i briše se iz Registra organizatora naobrazbe odraslih."
* čl. 10 st. 1 and 2: organisers are schools, higher education institutions, centres and other institutions, and for non-formal
  education also "удружења грађана, привредни субјекти и друга правна лица". They are legal persons as a rule. A 'привредни
  субјект' may be a sole trader, so being a legal person is a separate field.

**The federal law.** Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25):

* čl. 32 st. 4: "Sud može zabraniti okrivljenom pravnom licu vršenje određene djelatnosti ili narediti zatvaranje
  poslovnih prostorija ili nametnuti druga ograničenja u vršenju djelatnosti pravnom licu u periodu do šest mjeseci koja
  se ukažu odgovarajućim u sprečavanju budućeg činjenja prekršaja."
* čl. 12 st. 1 and 2: cantonal laws may lay down misdemeanours, but "samo kazne i zaštitne mjere predviđene ovim zakonom
  i u granicama koje određuje ovaj zakon".
* čl. 113 st. 2: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon."
* čl. 28 st. 2 tač. 2: 'zabrana vršenja poziva, djelatnosti ili dužnosti' is one of the law's own protective measures.

**The collision.** For the same misdemeanour of the same organiser the cantonal law requires a permanent ban ('izriče se'); the federal law
lets a court ban a legal person's activity for six months at most. No decision honours both.

**Readings.**

* A ban on running adult education programmes is a ban on a certain activity (čl. 28 st. 2 tač. 2, čl. 32 st. 4 'određene
  djelatnosti'; the cantonal law itself calls adult education a 'djelatnost'), so it is no 'dodatna vrsta' of measure
  under čl. 28 st. 3. That paragraph lets laws add kinds of measures, not lengthen the listed ones.
* 'u periodu do šest mjeseci' is read with all three measures of čl. 32 st. 4, not only with 'druga ograničenja'. Otherwise
  the gravest of them would have no limit, though čl. 30 presupposes a 'najvišu zakonsku granicu trajanja te vrste zaštitne
  mjere' and st. 3 gives one for natural persons. `no_collision_if_limit_on_other_restrictions_only` shows what
  the other reading would give.
* 'koja se ukažu odgovarajućim' is a further condition on what the court may order. It can only narrow the federal power,
  so it is left out: the upper limit alone gives the collision, and no open term is needed.
* Čl. 32 st. 4 speaks of the court. A sanction imposed by an authorised body's misdemeanour order (čl. 16 st. 2, čl. 29 st. 3)
  is left outside its scope.
* The deletion from the Register is a further consequence of st. 3. It is not modelled: the ban alone collides.
* Čl. 29 st. 1 of the federal law (a measure is revoked when its reasons cease) does not make a permanent ban one of a limited
  period: the measure as imposed has no end.

**Priority.** Two legal orders: neither *specialis* nor *posterior* applies, and neither article yields. Čl. 113 st. 2 names
the federal norm as the one to apply. That makes the cantonal norm unlawful where it collides and does not settle the pair
(docs/method/conflicts.md, "Čl. 113"): `conflict_with_priority_clause`, `federal_prevails`.
-/

namespace BihLaw.Findings.Bih1768CrossCheck

open BihLaw

/-- Who imposes the sanction (federal law čl. 16). -/
inductive Organ where
  | sud
  | ovlasteniOrgan
  deriving Repr, DecidableEq

/-- The breaches of čl. 58 st. 1, by point. -/
inductive Tacka where
  /-- the activity begun before the decision on accreditation -/
  | a
  /-- the activity not carried out according to the programme -/
  | b
  /-- new programmes begun before the decision that the conditions are met -/
  | c
  /-- a public document issued contrary to čl. 30 and 31 -/
  | d
  /-- programmes shorter than čl. 32 prescribes -/
  | e
  deriving Repr, DecidableEq

/-- One offender found responsible for a misdemeanour, for whom the sanction is now fixed. -/
structure Situation where
  /-- an organiser of adult education, formal or non-formal (čl. 10 st. 1 and 2) -/
  organizator : Bool
  /-- the offender is a legal person (federal law čl. 32 st. 4 'okrivljenom pravnom licu') -/
  pravnoLice : Bool
  /-- the breach of čl. 58 st. 1 for which the offender is found responsible; `none` when there is none -/
  prekrsaj : Option Tacka
  /-- who imposes the sanction -/
  izrice : Organ

/-- What is decided about running the programmes. -/
inductive Zabrana where
  | bez
  | mjeseci (n : Nat)
  | trajna
  deriving Repr, DecidableEq

/-- No ban, or one of at most `n` months. -/
def Zabrana.najvise (n : Nat) : Zabrana → Prop
  | .bez => True
  | .mjeseci m => m ≤ n
  | .trajna => False

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski"
    rank := .law
    act := "Закон о образовању одраслих"
    gazette := "Službene novine Tuzlanskog kantona 9/15, 5/22"
    article := "čl. 58 st. 3" }

def federalSource : Source :=
  { jurisdiction := .fbih
    rank := .law
    act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25"
    article := "čl. 32 st. 4" }

/-- Cantonal law čl. 58 st. 3. Conditions: an organiser of adult education, found responsible for a misdemeanour of st. 1 (any
point). The measure 'izriče se': the ban must be imposed, and it is permanent. -/
def cantonalBan : Norm Situation Zabrana :=
  { source := cantonalSource
    scope := fun s => s.organizator = true ∧ ∃ t, s.prekrsaj = some t
    deontic := .duty fun _ c => c = .trajna }

/-- Federal law čl. 32 st. 4 with čl. 12 st. 2. Conditions: the offender is a legal person, found responsible for a
misdemeanour, and the court imposes the sanction. If the court bans the activity, the ban lasts at most six months. -/
def sixMonths : Norm Situation Zabrana :=
  { source := federalSource
    scope := fun s => s.pravnoLice = true ∧ (∃ t, s.prekrsaj = some t) ∧ s.izrice = .sud
    deontic := .duty fun _ c => c.najvise 6 }

/-- A centre for adult education, a legal person, ran a programme for a shorter time than čl. 32 prescribes (point e). The court
finds it responsible and fixes the sanction. -/
def witness : Situation :=
  { organizator := true
    pravnoLice := true
    prekrsaj := some .e
    izrice := .sud }

theorem cantonalBan_witness : cantonalBan.applies witness := 
  Norm.applies_of_no_exceptions rfl ⟨rfl, _, rfl⟩

theorem sixMonths_witness : sixMonths.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨_, rfl⟩, rfl⟩

theorem clash (s : Situation) : Deontic.Clash cantonalBan.deontic sixMonths.deontic s := by
  intro c ⟨hc, hf⟩
  subst hc
  exact hf

/-- Neither norm is settled over the other: two legal orders, and neither article yields. -/
theorem unsettled : ¬ Settled cantonalBan sixMonths ∧ ¬ Settled sixMonths cantonalBan :=
  unsettled_of_order_ne (by simp [cantonalBan, sixMonths, cantonalSource, federalSource]) (fun h => h) (fun h => h)

/-- **The conflict.** In `witness` čl. 58 st. 3 applies (an organiser, a misdemeanour of st. 1) and so does čl. 32 st. 4 (a legal person, a
misdemeanour, the court). The first requires a permanent ban, the second allows none over six months. -/
theorem conflict : GenuineConflict cantonalBan sixMonths :=
  ⟨witness, ⟨cantonalBan_witness, sixMonths_witness, clash witness⟩, unsettled⟩

/-- The collision is not special to the witness: it arises wherever both norms govern. -/
theorem collide_wherever_both_govern (s : Situation) (ha : cantonalBan.applies s) (hb : sixMonths.applies s) :
    Collide cantonalBan sixMonths s :=
  ⟨ha, hb, clash s⟩

/-- The federal norm with the priority čl. 113 st. 2 gives it: "U slučaju da su drugi zakoni u Federaciji u suprotnosti sa
ovim zakonom primjenjivat će se ovaj zakon." -/
def sixMonthsWithClause : Norm Situation Zabrana :=
  { sixMonths with outranks := fun src => src.act = cantonalSource.act }

theorem conflict_with_priority_clause : GenuineConflict cantonalBan sixMonthsWithClause :=
  ⟨witness, ⟨cantonalBan_witness, sixMonths_witness, clash witness⟩,
    unsettled_of_order_ne (by simp [cantonalBan, sixMonthsWithClause, sixMonths, cantonalSource, federalSource])
      (fun h => h) (fun h => h)⟩

/-- By čl. 113 st. 2 the court applies the federal limit in the witness. -/
theorem federal_prevails : Prevails sixMonthsWithClause cantonalBan witness := by
  refine ⟨sixMonths_witness, cantonalBan_witness, ⟨.superior, Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
  intro β h
  cases β <;>
    simp [PrevailsBy, SameOrder, StateConstitutionOver, cantonalBan, sixMonthsWithClause, sixMonths, cantonalSource,
      federalSource] at h

/-- Čl. 32 st. 4 read with the six months on 'druga ograničenja' only: a ban on an activity then has no limit there. -/
def limitOnOtherRestrictionsOnly : Norm Situation Zabrana :=
  { sixMonths with deontic := .duty fun _ _ => True }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_limit_on_other_restrictions_only (s : Situation) :
    ¬ Collide cantonalBan limitOnOtherRestrictionsOnly s := by
  intro ⟨_, _, h⟩
  exact h .trajna ⟨rfl, trivial⟩

/-- Control: for an offender that is not a legal person čl. 32 st. 4 does not apply and nothing collides. -/
theorem no_collision_if_not_legal_person (s : Situation) (h : s.pravnoLice = false) :
    ¬ Collide cantonalBan sixMonths s := by
  intro ⟨_, hb, _⟩
  have h' : s.pravnoLice = true := hb.1.1
  rw [h] at h'
  cases h'

end BihLaw.Findings.Bih1768CrossCheck
