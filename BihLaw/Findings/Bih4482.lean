import BihLaw.Defeasible

/-!
# BIH-4482: members of the Army of the Republic of BiH and the rights of defenders in Zapadnohercegovački kanton

Formalized in MH-3794.

FBiH Zakon o pravima branilaca i članova njihovih porodica (33/04 to 6/26; čl. 2 as written by 90/17):

* čl. 2 st. 1: 'Braniocima, u smislu ovog zakona smatraju se pripadnici Armije Republike Bosne i Hercegovine, Hrvatskog vijeća obrane i policije nadležnog
  organa unutrašnjih poslova (u daljnjem tekstu: Oružane snage), a koji su učestvovali u odbrani suvereniteta i cjelovitosti Bosne i Hercegovine …, od
  18.09.1991. do 23.12.1996. godine, odnosno do prestanka neposredne ratne opasnosti i koji su demobilizirani rješenjem nadležnog vojnog organa, kao i lice
  koje je učestvovalo u pripremi za odbranu i u odbrani Bosne i Hercegovine.'
* čl. 2 st. 5: 'Pojmovi i definicije iz ovog člana koriste se i primjenjuju kod regulisanja prava i pogodnosti u svim oblastima i nivoima vlasti koje se tiču
  branilaca i članova njihovih porodica.'

Zapadnohercegovački kanton, Zakon o dopunskim pravima branitelja i članova njihovih obitelji (3/20 to 22/22):

* čl. 3: 'Posebni izrazi koji reguliraju područje braniteljsko-invalidske zaštite, imaju sljedeća značenja: a) Braniteljem, smatra se pripadnik Hrvatskog
  vijeća odbrane i policije nadležnog tijela unutarnjih poslova te pripadnik hrvatskih obrambenih snaga (HOS-a),(u daljem tekstu: Oružane snage) koji je
  sudjelovao u obrani … od 18.09.1991. do 23.12.1996.godine, odnosno do prestanka izravne ratne opasnosti i koji je razvojačen rješenjem nadležnog vojnog ili
  policijskog tijela, kao i osoba koja je sudjelovala u pripremi za obranu i u obrani Bosne i Hercegovine u razdoblju prije 18.09.1991.godine, a koje je
  angažirano od nadležnih tijela.'
* čl. 9 st. 1, 6, 4, 5, 7: the demobilised defender, the war invalid and the families are defined through these 'Oružane snage' or through čl. 3. The federal čl. 2
  st. 1 defines 'Oružane snage' too, with the Army in them, so the clash passes on to these groups.
* čl. 1, 22: the rights belong to these groups, resident in the canton. Čl. 25, 26: the fee subsidies for them 'bit će regulirana posebnim propisima nadležnih
  tijela jedinica lokalne samouprave'; čl. 16 st. 3, 31 st. 3: the ministry adopts the rulebooks on one-off aid.

**Whom st. 5 binds.** 'Kod regulisanja' speaks of making rules: the three federal laws on veterans use 'regulisati' only for what a regulation (or a treaty) does ('propis kojim se
reguliše', čl. 28a st. 3; 'propisima koji reguliraju', čl. 27 st. 4) and 'rješavati' for what a body does with a claim (čl. 38). 'I primjenjuju' may take in the
body that decides, but that is an inference. The proof does not need it. The cantonal law sends its rights on to further rules, and whoever writes those (a
municipal council under čl. 26, the ministry under čl. 16 and 31) 'regulates rights of defenders' at a level of government in the plainest sense, and has to
keep to the cantonal law's own terms too. So `conflict` stands on the narrow reading; on the wide one the body that decides a claim is caught as well
(`conflict_for_deciding_body`), and on the narrow one it is not (`no_collision_for_deciding_body`).

**What is claimed of each duty.** Of the federal one only that whoever is a 'branilac' is counted as one; of the cantonal one only that nobody else than its čl. 3 a)
names is. So the canton's addition of the HOS collides with nothing (`no_collision_for_others`).

**Priority.** Two legal orders; neither law yields to the other.
-/

namespace BihLaw.Findings.Bih4482

open BihLaw

inductive Force where
  | army
  | hvo
  | police
  | hos
  | noForce
  deriving DecidableEq, Repr

/-- A person resident in the canton, and the act in which a cantonal or municipal body says whether persons like this one are defenders. -/
structure Case where
  /-- the body makes rules on rights of defenders (`false`: it decides a claim) -/
  makesRules : Bool
  /-- the rights are those of the cantonal law -/
  underCantonalLaw : Bool
  force : Force
  /-- took part in the defence between 18. 9. 1991 and 23. 12. 1996 -/
  foughtInPeriod : Bool
  /-- demobilised by a decision of the competent military body -/
  releasedByMilitary : Bool
  /-- demobilised by a decision of the competent police body -/
  releasedByPolice : Bool
  /-- took part in preparing the defence and in the defence (federal st. 1, second half) -/
  preparedAndDefended : Bool
  /-- did so before 18. 9. 1991, engaged by the competent bodies (cantonal čl. 3 a), second half) -/
  engagedBefore : Bool
  deriving Repr

/-- Federal čl. 2 st. 1. -/
def Case.federalDefender (s : Case) : Prop :=
  ((s.force = .army ∨ s.force = .hvo ∨ s.force = .police) ∧ s.foughtInPeriod = true ∧ s.releasedByMilitary = true) ∨ s.preparedAndDefended = true

/-- Cantonal čl. 3 a). -/
def Case.cantonalDefender (s : Case) : Prop :=
  ((s.force = .hvo ∨ s.force = .police ∨ s.force = .hos) ∧ s.foughtInPeriod = true ∧ (s.releasedByMilitary = true ∨ s.releasedByPolice = true)) ∨
    s.engagedBefore = true

/-- Whether the rule (or the decision) counts the person as a defender. -/
abbrev Counts := Bool

/-- The two readings of 'koriste se i primjenjuju kod regulisanja'. -/
inductive Reach where
  | rulemakers
  | everyBody
  deriving DecidableEq, Repr

/-- Čl. 2 st. 1 and 5 (quoted above). -/
def federalTerm (r : Reach) : Norm Case Counts :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima branilaca i članova njihovih porodica"
        gazette := "Službene novine Federacije BiH 33/04, 56/05, 70/07, 9/10, 90/17, 29/22, 60/24, 6/26", article := "čl. 2 st. 1, 5" }
    scope := fun s => match r with
      | .rulemakers => s.makesRules = true
      | .everyBody => True
    deontic := .duty fun s c => s.federalDefender → c = true }

/-- Čl. 3 tač. a with čl. 1, 9, 26 (quoted above). -/
def cantonalTerm : Norm Case Counts :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji"
        gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22", article := "čl. 3 tač. a" }
    scope := fun s => s.underCantonalLaw = true
    deontic := .duty fun s c => c = true → s.cantonalDefender }

/-- A soldier of the Army of the Republic of BiH from May 1992 to the end, demobilised by decision; rules are made, or a claim is decided. -/
def soldier (rules : Bool) : Case :=
  { makesRules := rules, underCantonalLaw := true, force := .army, foughtInPeriod := true, releasedByMilitary := true, releasedByPolice := false
    preparedAndDefended := false, engagedBefore := false }

theorem clash (rules : Bool) (c : Counts) :
    ¬ (((soldier rules).federalDefender → c = true) ∧ (c = true → (soldier rules).cantonalDefender)) := by
  intro ⟨hf, hk⟩
  have h := hk (hf (Or.inl ⟨Or.inl rfl, rfl, rfl⟩))
  simp [Case.cantonalDefender, soldier] at h

/-- Witness: a municipal council of the canton lays down the fee subsidies of čl. 25 and 26. By the federal law its rules have to count a demobilised soldier of
the Army of the Republic of BiH as a defender; by the cantonal law, whose right it regulates, such a person is none. Narrow reading of st. 5. -/
theorem conflict : GenuineConflict (federalTerm .rulemakers) cantonalTerm :=
  ⟨soldier true, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, clash true⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- On the wide reading the body that decides a claim is caught too. -/
theorem conflict_for_deciding_body : GenuineConflictAt (federalTerm .everyBody) cantonalTerm (soldier false) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, clash false⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: on the narrow reading a body that only decides claims has one duty, that of the cantonal law. -/
theorem no_collision_for_deciding_body (s : Case) (h : s.makesRules = false) : ¬ Collide (federalTerm .rulemakers) cantonalTerm s := by
  intro hc
  have h' : s.makesRules = true := hc.1.1
  rw [h] at h'
  cases h'

/-- Control: for whoever is a defender under both laws, or not under the federal one (the HOS), nothing collides. -/
theorem no_collision_for_others (r : Reach) (s : Case) (h : s.cantonalDefender ∨ ¬ s.federalDefender) :
    ¬ Collide (federalTerm r) cantonalTerm s := by
  intro hc
  rcases h with h | h
  · exact hc.2.2 true ⟨fun _ => rfl, fun _ => h⟩
  · exact hc.2.2 false ⟨fun hf => absurd hf h, fun hf => Bool.noConfusion hf⟩

end BihLaw.Findings.Bih4482
