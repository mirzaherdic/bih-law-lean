import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal
import BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI

/-!
# BIH-0457: from 1. 1. 2027 a dom zdravlja staffs its patronage service (community nursing) with nurses who are not the team of two first-cycle VSS nurses with community-care and palliative training: allowed, as polyvalent patronage is given by a nurse with first-cycle higher education or a viša nurse, and exceptionally an SSS nurse with patronage training (FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra čl. 37) vs the patronage activity is given by that team (čl. 66 st. 1 of the same rulebook, as replaced by 1/26)

The Federal Minister of Health's Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje
zdravstvene djelatnosti u zdravstvenim ustanovama (Službene novine Federacije BiH 5/20, 1/26), adopted under čl. 55 st. 4
of the Zakon o zdravstvenoj zaštiti (46/10, 75/13). Čl. 1 st. 2: 'Uvjeti prostora, opreme i kadra iz stava (1) ovog
člana predstavljaju minimum uvjeta koje mora ispunjavati zdravstvena ustanova.' Formalized in MH-613.

Dates (the generated module `BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI`,
from `meta.json` `validity`). Čl. 37 is the text of 5/20 (in force and applied from 30. 1. 2020; 1/26 did not touch
it): left undated, it governs on every day in question. Čl. 66 is the text of 1/26 čl. 8 (1/26 published 9. 1. 2026, in
force 17. 1. 2026), applied from 1. 1. 2027 ('a počet će se primjenjivati 01.01.2027. godine', 1/26 čl. 21): `group1`.
1/26 čl. 20 tač. b (an earlier start during 2026 for a dom zdravlja that meets the conditions for the health-promotion
centre and the family medicine teams) is not modelled; it can only widen the window. MH-516 records a twelve-month
period for health institutions to align their work (1/26 čl. 19, whose text is not in `corpus/`); the witness day,
1. 3. 2027, is after twelve months from 17. 1. 2026 too. The 5/20 text of čl. 66 ('Stručni kadar za palijativnu njegu')
staffed the palliative-care surgery and team and did not touch patronage.

The texts, read whole.
* Sub-title 'c) Djelatnost polivalentnih patronažnih sestara u zajednici' over čl. 35–37. Čl. 35: 'Za patronažnu
  djelatnost dom zdravlja treba osigurati sljedeće prostorije: …'. Čl. 36 st. 1: equipment 'Za djelatnost polivalentnih
  patronažnih sestara-tehničara-služba sestara u zajednici', including the bag 'za izvođenje preventivnih i kućnih
  posjeta trudnice, bebe i porodilje i torba i oprema za izvođenje zdravstvene njege u domu'; st. 8: 'Za pružanje
  zdravstvenih usluga njege u kući potrebno je imati i …'; st. 9: 'Za patronažnu djelatnost potrebno je osigurati
  automobil za terenski rad.' Čl. 37 ('Stručni kadar za patronažnu djelatnost'): 'Polivalentnu patronažnu zaštitu pruža
  medicinska sestra-tehničar sa završenim prvim ciklusom visokog obrazovanja ili viša medicinska sestra-tehničar ili,
  izuzetno, medicinska sestra-tehničar SSS sa dodatnom edukacijom za polivalentne patronažne sestre, koja se dokazuje
  izdatim uvjerenjem u skladu sa Pravilnikom za dodatnu edukaciju polivalentnih patronažnih sestara …'.
* Sub-title 'k) Djelatnost palijativne njege u domu zdravlja' over čl. 63–66. Čl. 66 (1/26; 'Stručni kadar za
  patronažnu djelatnost/zdravstvenu njegu u zajednici') st. 1: 'Patronažnu djelatnost, odnosno zdravstvenu njegu u
  zajednici, koja obuhvata zdravstvenu njegu u kući i palijativnu njegu, pruža radni tim u sljedećem sastavu: a) jedna
  medicinska sestra/tehničar za završenim prvim ciklusom VSS sa dodatnom edukacijom iz zdravstvene njege u zajednici i
  b) jedna medicinska sestra/tehničar za završenim prvim ciklusom VSS sa dodatnom edukacijom iz palijativne njege.' St. 2
  and 3: pain therapy and the psychologist, social worker and physiotherapist in palliative care.

Readings the proof rests on.
* **What čl. 66 st. 1 staffs (`Reading`).** Read as the whole activity (`Reading.wholeActivity`): its object is
  'Patronažnu djelatnost', 'odnosno' makes community nursing another name for it, and the relative clause, set off by
  commas, describes what the activity comprises; its title is that of čl. 37 ('Stručni kadar za patronažnu djelatnost')
  with the new name added. Then the two articles staff one activity, with the same conditions, and collide; neither is
  the special one and *lex posterior* does not order provisions of one act (1/26 is consolidated into it). Read as
  staffing only home care and palliative care (`Reading.homeAndPalliativeOnly`; the article stands under the
  palliative-care sub-title k), and 'koja obuhvata …' can be read as restricting): čl. 66 is then the narrower rule, for
  those parts of patronage, and *lex specialis* settles the collision for it, leaving čl. 37 the preventive visits
  (`settled_on_homeAndPalliativeOnly`); no defect then. The module proves the conflict on `Reading.wholeActivity`.
* Čl. 66 st. 1 with čl. 1 st. 2 is a duty on the dom zdravlja: the activity must be staffed with that team (a minimum).
  A service that has the team may use other nurses as well; the collision is in staffing the service **without** the
  team, which čl. 37 allows.
* Čl. 37 is a permission: the service may be staffed with nurses with first-cycle higher education or viša nurses (no
  further training required), and 'izuzetno' with SSS nurses holding the patronage certificate. 'izuzetno' gives no
  criteria: it is an `OpenTerm` (`izuzetno`), used only for the SSS limb. The theorem `conflict` does not rest on it: its
  witness staffs the service with viša nurses, which čl. 37 allows outright. The SSS case of the finding's first
  statement collides where the term is determined to be met (`sss_allowed_refused`).
* The witness is home care, which both readings put under čl. 66 and which čl. 37's service gives (čl. 36 st. 1, 3, 8).

Modelling choices.
* Situation: care given by a dom zdravlja's patronage service (the type's restriction, both norms alike): its kind
  (a preventive visit, home nursing care, palliative care) and the day. Conduct: how the service is staffed.
* Čl. 66 is dated with `group1` (`Norm.dated`, time = the day of the care). Two provisions of one act, one legal order
  and rank; on the stated reading the same conditions and neither yields: `unsettled_within_act`.
-/

namespace BihLaw.Findings.Bih0457

open BihLaw

/-- What rulebook čl. 66 st. 1 staffs. -/
inductive Reading where
  /-- The whole patronage activity (community nursing). -/
  | wholeActivity
  /-- Only its home care and palliative care. -/
  | homeAndPalliativeOnly
  deriving Repr, DecidableEq

/-- The kind of care the patronage service gives. -/
inductive CareKind where
  /-- A preventive visit (pregnant woman, newborn, mother; čl. 36 st. 2). -/
  | preventive
  /-- Home nursing care (zdravstvena njega u kući; čl. 36 st. 3, 8). -/
  | homeCare
  /-- Palliative care. -/
  | palliative
  deriving Repr, DecidableEq

/-- Care given by a dom zdravlja's patronage service (polyvalent patronage nurses, community nursing). -/
structure Care where
  kind : CareKind
  /-- The day the care is given. -/
  day : Date
  deriving Repr

/-- How the service is staffed. -/
inductive Staffing where
  /-- The team of čl. 66 st. 1 is part of it: a first-cycle VSS nurse with community-care training and one with
  palliative training. -/
  | vssTeam66
  /-- Only nurses with first-cycle higher education or viša nurses, without that team. -/
  | firstCycleOrVisaOnly
  /-- Only SSS nurses with the patronage certificate. -/
  | sssCertifiedOnly
  deriving Repr, DecidableEq

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- 'izuzetno' in čl. 37: when an SSS nurse may give polyvalent patronage. -/
def izuzetno : OpenTerm Care :=
  { term := "izuzetno"
    source := rulebookSrc "čl. 37"
    decidedBy := "the dom zdravlja staffing the service, subject to the cantonal or federal minister of health deciding whether it meets the staffing conditions (rulebook čl. 217)"
    why := "the article names no case in which the exception applies" }

/-- Rulebook čl. 37: "Polivalentnu patronažnu zaštitu pruža medicinska sestra-tehničar sa završenim prvim ciklusom
visokog obrazovanja ili viša medicinska sestra-tehničar ili, izuzetno, medicinska sestra-tehničar SSS sa dodatnom
edukacijom za polivalentne patronažne sestre, koja se dokazuje izdatim uvjerenjem …"

Conditions encoded: care given by the patronage service (the type). Allowed: staffing with first-cycle VSS nurses (the
team of čl. 66 included) or viša nurses, and, where `izuzetno` holds, with certified SSS nurses. -/
def patronage37 : Norm Care Staffing :=
  { source := rulebookSrc "čl. 37"
    scope := fun _ => True
    deontic := .permission fun s c =>
      c = .vssTeam66 ∨ c = .firstCycleOrVisaOnly ∨ (c = .sssCertifiedOnly ∧ izuzetno.Holds s) }

/-- Rulebook čl. 66 st. 1 (1/26), with čl. 1 st. 2: "Patronažnu djelatnost, odnosno zdravstvenu njegu u zajednici, koja
obuhvata zdravstvenu njegu u kući i palijativnu njegu, pruža radni tim u sljedećem sastavu: a) jedna medicinska
sestra/tehničar za završenim prvim ciklusom VSS sa dodatnom edukacijom iz zdravstvene njege u zajednici i b) jedna
medicinska sestra/tehničar za završenim prvim ciklusom VSS sa dodatnom edukacijom iz palijativne njege."

Conditions encoded: on `Reading.wholeActivity`, any care of the service; on `Reading.homeAndPalliativeOnly`, home care
and palliative care. Compliant: the team is part of the service. Undated; `team66Dated` adds 1/26's dates. -/
def team66 (r : Reading) : Norm Care Staffing :=
  { source := rulebookSrc "čl. 66 st. 1"
    scope := fun s => r = .wholeActivity ∨ s.kind ≠ .preventive
    deontic := .duty fun _ c => c = .vssTeam66 }

/-- The dates of čl. 66 as written by 1/26: applied from 1. 1. 2027, read on the day of the care. -/
def τ66 : Temporal Care :=
  { validity := BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI.group1 Care,
    source := BihLaw.Validity.Generated.FbihPravilnikOBlizimUvjetimaProstoraOpremeIKadraZaOsnivanjeI.src "čl. 21 of 1/26",
    time := Care.day }

/-- Rulebook čl. 66 st. 1, governing only from 1. 1. 2027. -/
def team66Dated (r : Reading) : Norm Care Staffing := (team66 r).dated τ66

/-- Witness: home nursing care given by the patronage service on 1 March 2027. -/
def witness : Care := { kind := .homeCare, day := ⟨2027, 3, 1⟩ }

theorem governs_of (s : Care) (h : (⟨2027, 1, 1⟩ : Date) ≤ s.day) : τ66.Governs s :=
  ⟨h, Or.inl trivial⟩

theorem collide_of (r : Reading) (s : Care) (hk : s.kind ≠ .preventive) (hd : (⟨2027, 1, 1⟩ : Date) ≤ s.day) :
    Collide patronage37 (team66Dated r) s :=
  ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.dated_applies.2 ⟨Norm.applies_of_no_exceptions rfl (Or.inr hk), governs_of s hd⟩,
    ⟨.firstCycleOrVisaOnly, Or.inr (Or.inl rfl), fun h => Staffing.noConfusion h⟩⟩

theorem collide : Collide patronage37 (team66Dated .wholeActivity) witness :=
  collide_of .wholeActivity witness (fun h => CareKind.noConfusion h) (by decide)

/-- On the stated reading the two provisions have the same conditions. -/
theorem same_scope (t : Care) : patronage37.scope t ↔ (team66Dated .wholeActivity).scope t :=
  ⟨fun _ => Or.inl rfl, fun _ => trivial⟩

/-- The witness in words: on 1 March 2027 the patronage service of a dom zdravlja, staffed with three viša nurses and no
first-cycle VSS nurse with community-care or palliative training, visits a bedridden patient at home to dress a pressure
ulcer. Čl. 37: polyvalent patronage is given by a viša nurse, so the service may be staffed so. Čl. 66 st. 1, applied
from 1. 1. 2027: the patronage activity, community nursing with home care, is given by the team of two first-cycle VSS
nurses with the two trainings, a minimum the institution must meet, so the service fails it. One allows what the other
forbids. They are provisions of one act with the same conditions and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict patronage37 (team66Dated .wholeActivity) :=
  ⟨witness, collide,
    unsettled_within_act rfl rfl same_scope (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The SSS case: where 'izuzetno' is determined to be met, čl. 37 allows a service of certified SSS nurses only, which
čl. 66 st. 1 refuses. -/
theorem sss_allowed_refused (s : Care) (h : izuzetno.Holds s) :
    (Deontic.Clash patronage37.deontic (team66Dated .wholeActivity).deontic s) :=
  ⟨.sssCertifiedOnly, Or.inr (Or.inr ⟨rfl, h⟩), fun h => Staffing.noConfusion h⟩

/-- On `Reading.homeAndPalliativeOnly` čl. 66 is the narrower provision of the same act and *lex specialis* settles the
collision for it: no defect on that reading. -/
theorem settled_on_homeAndPalliativeOnly :
    Settled (team66Dated .homeAndPalliativeOnly) patronage37 := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  refine ⟨{ kind := .preventive, day := ⟨2027, 3, 1⟩ }, trivial, ?_⟩
  intro h
  rcases h with h | h
  · exact Reading.noConfusion h
  · exact h rfl

/-- … so on that reading there is no genuine conflict anywhere. -/
theorem no_genuine_on_homeAndPalliativeOnly (s : Care) :
    ¬ GenuineConflictAt patronage37 (team66Dated .homeAndPalliativeOnly) s :=
  not_genuine_of_settled (Or.inr settled_on_homeAndPalliativeOnly)

/-- Control: before 1. 1. 2027 the new čl. 66 does not govern; nothing collides. -/
theorem no_collision_before_2027 (r : Reading) (s : Care) (h : s.day < (⟨2027, 1, 1⟩ : Date)) :
    ¬ Collide patronage37 (team66Dated r) s := by
  intro ⟨_, hb, _⟩
  have hg := (Norm.dated_applies.1 hb).2
  have h1 : (⟨2027, 1, 1⟩ : Date).key ≤ s.day.key := hg.1
  have h2 : s.day.key < (⟨2027, 1, 1⟩ : Date).key := h
  omega

/-- Control: a service that has the team of čl. 66 meets both; only staffing without it is allowed by čl. 37 and
refused by čl. 66. -/
theorem team_honours_both (r : Reading) (s : Care) :
    (∃ p, patronage37.deontic = .permission p ∧ p s .vssTeam66) ∧
      (∃ g, (team66Dated r).deontic = .duty g ∧ g s .vssTeam66) :=
  ⟨⟨_, rfl, Or.inl rfl⟩, ⟨_, rfl, rfl⟩⟩

end BihLaw.Findings.Bih0457
