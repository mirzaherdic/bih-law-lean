import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3972: pay of the educator in extended stay at a preschool institution: from the cantonal budget (Zakon o predškolskom odgoju i obrazovanju čl. 31 st. 2) vs wholly from the parents' payments (Pedagoški standardi i normativi čl. V st. 6, čl. X st. 1)

Formalized in MH-3212.

Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26):
* čl. 31 st. 1: a preschool institution may, with the Ministry's prior consent, organise extended stay for pupils of the first two grades.
* čl. 31 st. 2: 'Sredstva za rad produženog boravka se osiguravaju na način da se rad zaposlenika u produženom boravku finansira iz Budžeta
  Kantona, a da se boravak i ishrana djece - korisnika usluge produženog boravka, finansira iz uplata roditelja na osnovu utvrđene ekonomske
  cijene boravka koju čine troškovi boravka i ishrane djece.'
* čl. 31 st. 4 leaves to the standards 'Postupak utvrđivanja uvjeta za produženi boravak', not its funding.
* čl. 97: 'U prijelaznom periodu bruto plate i topli obrok zaposlenika javnih predškolskih ustanova finansirat će se iz granta predškolskog
  obrazovanja - dječiji vrtići, a najkasnije do usvajanja rebalansa u tekućoj kalendarskoj godini ili budžeta … za narednu …'
* čl. 81 ('specijalnih programa … osiguravaju korisnici usluga') does not reach extended stay: čl. 5 st. 4 lists the special programmes without it.

Pedagoški standardi i normativi za predškolski odgoj i obrazovanje (27/18, 31/21, 26/22, 25/25):
* čl. V st. 6: 'Sredstva za rad produženog boravka u cijelosti se osiguravaju iz uplata roditelja, na osnovu utvrđene ekonomske cijene boravka
  koju čine troškovi za rad odgajatelja i troškovi boravka i ishrane djece.'
* čl. X st. 1, note ****: 'Odgajatelji angažovani u produženom boravku mogu biti finansirani isključivo iz vlastitih prihoda predškolske ustanove.'

Modelling choices.
* Conduct: how the cost of the educator's work is split between the cantonal budget, the parents and other sources.
* Founder: čl. 31 st. 2 speaks of every preschool institution. Čl. 14 and 79 have a town's or a private institution paid by its founder, so
  whether čl. 31 st. 2 reaches them may be doubted. The witness is an institution of the canton; `conflict_cantonal_only` proves the
  conflict with the norm limited to these.
* Čl. 97 is written as an exception of čl. 31 st. 2: in the transitional period another source is named. The witness lies after it.

Law čl. 96 st. 2: 'Do donošenja Pedagoških standarda i normativa iz člana 35. ovog Zakona primjenjivat će se postojeći Pedagoški
standardi i normativi za predškolski odgoj i obrazovanje („Službeni glasnik Unsko-sanskog kantona“, broj: 27/18, 31/21, 26/22 i 25/25).'
The standards apply only until new ones are adopted (`newStandards`), and stay a bylaw: the clause keeps them in application and does not
raise their rank (the reading of BIH-0286).

Priority: a law against the bylaw it keeps in application. *Superior* names the law and does not settle; *specialis* and *posterior* do not
reach across ranks; neither text has a clause giving way to the other (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih3972

inductive Founder where
  | canton | municipality | privatePerson
  deriving Repr, DecidableEq

/-- The work of an educator in extended stay at a preschool institution. Amounts in fening. -/
structure ExtendedStay where
  founder : Founder
  /-- Extended stay for pupils of grades one and two, with the Ministry's prior consent (law čl. 31 st. 1; standards čl. V st. 5). -/
  organisedWithConsent : Bool
  /-- The educator's work in extended stay costs this much; it is paid work. -/
  cost : Nat
  paid : 0 < cost
  /-- The transitional period of law čl. 97. -/
  transitional : Bool
  /-- New standards under the law have been adopted (čl. 96 st. 2). -/
  newStandards : Bool

/-- How the cost of the educator's work is met. -/
structure Funding where
  cantonalBudget : Nat
  parents : Nat
  other : Nat

/-- The shares add up to the cost: the work is paid. -/
def covers (s : ExtendedStay) (f : Funding) : Prop :=
  f.cantonalBudget + f.parents + f.other = s.cost

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26",
    article := article }

def standardsSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw,
    act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/18, 31/21, 26/22, 25/25",
    article := article }

/-- Law čl. 31 st. 2: 'rad zaposlenika u produženom boravku finansira [se] iz Budžeta Kantona'.
Conditions encoded: extended stay organised with consent. Exception: the transitional source of čl. 97. -/
def lawBudget : Norm ExtendedStay Funding :=
  { source := lawSource "čl. 31 st. 2"
    scope := fun s => s.organisedWithConsent = true
    exceptions := [{ source := lawSource "čl. 97", holds := fun s => s.transitional = true }]
    deontic := .duty fun s f => covers s f ∧ f.cantonalBudget = s.cost }

/-- Standards čl. V st. 6: 'u cijelosti se osiguravaju iz uplata roditelja', the educators' work included.
Conditions encoded: extended stay organised with consent; no new standards yet. -/
def standardsParents : Norm ExtendedStay Funding :=
  { source := standardsSource "čl. V st. 6"
    scope := fun s => s.organisedWithConsent = true ∧ s.newStandards = false
    deontic := .duty fun s f => covers s f ∧ f.parents = s.cost }

/-- Standards čl. X st. 1, note ****: 'isključivo iz vlastitih prihoda predškolske ustanove': nothing from the cantonal budget. -/
def standardsOwnRevenue : Norm ExtendedStay Funding :=
  { standardsParents with
    source := standardsSource "čl. X st. 1"
    deontic := .duty fun s f => covers s f ∧ f.cantonalBudget = 0 }

/-- Witness: a kindergarten of the canton in Bihać organises extended stay with the Ministry's consent, after the transitional period; its
educator's work there costs 1.800 KM a month. -/
def witness : ExtendedStay :=
  { founder := .canton, organisedWithConsent := true, cost := 180000, paid := by decide, transitional := false, newStandards := false }

theorem law_applies : lawBudget.applies witness :=
  ⟨rfl, by intro e he; cases he with
    | head => intro h; cases h
    | tail _ h => cases h⟩

/-- In the witness the law has the canton pay the educator and the standards have the parents pay all of it. Both govern: the stay is
organised with consent, čl. 97 no longer applies and no new standards exist. -/
theorem conflict : GenuineConflict lawBudget standardsParents := by
  refine ⟨witness, ⟨law_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro f ⟨⟨hc, hb⟩, ⟨_, hp⟩⟩
  have := witness.paid
  unfold covers at hc
  omega

/-- The same against čl. X st. 1: only from the institution's own revenue. -/
theorem conflict_own_revenue : GenuineConflict lawBudget standardsOwnRevenue := by
  refine ⟨witness, ⟨law_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro f ⟨⟨_, hb⟩, ⟨_, h0⟩⟩
  have := witness.paid
  omega

/-- Čl. 31 st. 2 limited to institutions the canton founded (čl. 14, 79 for the others). -/
def lawCantonalOnly : Norm ExtendedStay Funding :=
  { lawBudget with scope := fun s => s.organisedWithConsent = true ∧ s.founder = .canton }

/-- The conflict does not depend on whether čl. 31 st. 2 reaches private and municipal institutions. -/
theorem conflict_cantonal_only : GenuineConflict lawCantonalOnly standardsParents := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl⟩, law_applies.2⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩
  intro f ⟨⟨hc, hb⟩, ⟨_, hp⟩⟩
  have := witness.paid
  unfold covers at hc
  omega

/-- Control: in the transitional period of čl. 97 the law's rule is displaced and nothing collides. -/
theorem no_collision_transitional (s : ExtendedStay) (h : s.transitional = true) : ¬ Collide lawBudget standardsParents s :=
  not_collide_of_defeated_left ⟨_, List.Mem.head _, h⟩

/-- Control: once new standards are adopted the old ones no longer apply. -/
theorem no_collision_new_standards (s : ExtendedStay) (h : s.newStandards = true) : ¬ Collide lawBudget standardsParents s := by
  intro ⟨_, hb, _⟩
  have := hb.1.2
  rw [h] at this
  cases this

end BihLaw.Findings.Bih3972
