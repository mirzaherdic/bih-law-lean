import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3972, cross-check (MH-3716)

Second formalization, written without reading `BihLaw.Findings.Bih3972` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the texts in
`corpus/canton-unsko-sanski/zakon-o-predskolskom-odgoju-i-obrazovanju/articles.jsonl` (the law) and
`corpus/canton-unsko-sanski/pedagoski-standardi-i-normativi-za-predskolski-odgoj-i-obrazovanje/articles.jsonl`
(the standards; the original with its three amending acts applied by hand, as its `meta.json` says).

**The law, čl. 31.** St. 1: a preschool institution may "uz prethodnu saglasnost Ministarstva organizirati produženi
boravak, kao poseban neobavezni oblik odgojno-obrazovnog rada sa učenicima prvog i drugog razreda". St. 2: "Sredstva
za rad produženog boravka se osiguravaju na način da se rad zaposlenika u produženom boravku finansira iz Budžeta
Kantona, a da se boravak i ishrana djece … finansira iz uplata roditelja na osnovu utvrđene ekonomske cijene boravka
koju čine troškovi boravka i ishrane djece."

**The standards.** Čl. V st. 5: "program produženog boravka za djecu školskog uzrasta (I i II razreda …), uz prethodnu
saglasnost Ministarstva". Čl. V st. 6: "Sredstva za rad produženog boravka u cijelosti se osiguravaju iz uplata
roditelja, na osnovu utvrđene ekonomske cijene boravka koju čine troškovi za rad odgajatelja i troškovi boravka i
ishrane djece." Čl. X st. 1, note ****: "Odgajatelji angažovani u produženom boravku mogu biti finansirani isključivo
iz vlastitih prihoda predškolske ustanove."

**What was read beside them.** Čl. 31 st. 4 leaves to the standards "postupak utvrđivanja uvjeta", not who pays. Čl. 81
(users pay for "specijalnih programa rada" and food) does not name extended stay, which čl. 5 st. 4 does not count
among the special programmes either. Čl. 97 pays the staff of public institutions from a grant of the same budget in
the transitional period. Čl. 14 st. 2 and 79 st. 4 have private institutions paid by the founder, so the witness is a
public institution of the Canton (čl. 14 st. 1, 79 st. 2); čl. 31 st. 2 itself makes no difference.

**Čl. 96 st. 2 of the law.** "Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona
primjenjivat će se postojeći Pedagoški standardi i normativi za predškolski odgoj i obrazovanje („Službeni
glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25)." It keeps the standards applicable after the
law under which they were adopted ended, so both norms are in force together. It does not say that they
prevail over the law's own articles, so the law's norm has no `yields`. That is a reading: if the law stepped back
behind the standards until new ones are made, the pair would be settled (`settled_if_law_steps_back`).
No dates are given: *posterior* does not reach across ranks.
-/

namespace BihLaw.Findings.Bih3972CrossCheck

open BihLaw

def lawAct : String := "Zakon o predškolskom odgoju i obrazovanju"

def standardsAct : String := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje"

def lawSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := lawAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := "čl. 31 st. 2" }

def standardsSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := standardsAct,
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25", article := "čl. V st. 6, čl. X st. 1" }

/-- Extended stay at a preschool institution.

* `cantonalPublic`: a public institution founded by the Assembly of the Canton;
* `schoolPupils`: it is for pupils of the first and second grade;
* `consent`: the Ministry gave its prior consent;
* `educatorPay`: the monthly cost, in fening, of the work of the educators employed in it. -/
structure Situation where
  cantonalPublic : Bool
  schoolPupils : Bool
  consent : Bool
  educatorPay : Nat

/-- From which source the educators' work is paid, in fening. -/
structure Conduct where
  budget : Nat
  parents : Nat
  other : Nat

/-- Extended stay as both acts describe it (law čl. 31 st. 1; standards čl. V st. 5). -/
def extendedStay (s : Situation) : Prop := s.schoolPupils = true ∧ s.consent = true

/-- Law čl. 31 st. 2: "rad zaposlenika u produženom boravku finansira iz Budžeta Kantona". The paragraph makes
no difference between public and private institutions, so the scope makes none. -/
def lawNorm : Norm Situation Conduct :=
  { source := lawSource,
    scope := extendedStay,
    deontic := .duty fun s c => c.budget = s.educatorPay ∧ c.parents = 0 ∧ c.other = 0 }

/-- Standards čl. V st. 6: the means "u cijelosti se osiguravaju iz uplata roditelja", and the price they pay includes
"troškovi za rad odgajatelja"; čl. X st. 1, note ****: "isključivo iz vlastitih prihoda". -/
def standardsNorm : Norm Situation Conduct :=
  { source := standardsSource,
    scope := extendedStay,
    deontic := .duty fun s c => c.parents = s.educatorPay ∧ c.budget = 0 ∧ c.other = 0 }

/-- A public preschool institution of the Canton runs extended stay for first and second grade pupils with the
Ministry's consent; the educators' work costs 3.000 KM a month. -/
def witness : Situation :=
  { cantonalPublic := true, schoolPupils := true, consent := true, educatorPay := 300000 }

theorem collide : Collide lawNorm standardsNorm witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩
  intro c h
  have h1 : c.budget = 300000 := h.1.1
  have h2 : c.budget = 0 := h.2.2.1
  omega

/-- The educators' pay cannot come wholly from the cantonal budget and wholly from the parents. -/

theorem conflict : GenuineConflict lawNorm standardsNorm :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior* says which norm to apply: the law. It does not settle the pair. -/
theorem law_prevails : Prevails lawNorm standardsNorm witness :=
  (superior_beats_posterior (a := lawNorm) (b := standardsNorm) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Control: the law's norm read as stepping back behind the standards čl. 96 st. 2 keeps applicable. -/
def lawNormSteppingBack : Norm Situation Conduct :=
  { lawNorm with yields := fun src => src.act = standardsAct }

/-- Control: on that reading the standards prevail by an express clause and nothing is left to certify. -/
theorem settled_if_law_steps_back : Settled standardsNorm lawNormSteppingBack := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | posterior => exact absurd (show Rank.law = Rank.bylaw from hp.2.1) (by decide)
  | superior => exact hp.2 rfl
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih3972CrossCheck
