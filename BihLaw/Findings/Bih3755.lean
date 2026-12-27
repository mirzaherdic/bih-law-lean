import BihLaw.Defects

/-!
# BIH-3755 (rejected): constitutional questions put by the Human Rights Court (Zakon o postupku pred Ustavnim sudom FBiH čl. 39 st. 2), a court whose constitutional basis ended

Decided in MH-2476.

* Law 6/95, 37/03 čl. 39 st. 2: 'Ако Уставни суд одлучује о уставним питањима која му предочи Врховни суд Федерације Босне и Херцеговине, Суд за људска права или кантонални
  суд, странке у поступку су све стране у том, судском поступку.' Čl. 36 names the same three courts.
* Constitution čl. IX.11e st. 1: 'U roku od tri mjeseca od dana usvajanja ovih amandmana prestat će se primjenjivati odredbe ovog ustava koje se odnose na Sud za ljudska prava
  Federacije Bosne i Hercegovine.' Čl. IV.C.10 st. 4: the Constitutional Court decides questions 'koja mu predoči Vrhovni sud ili neki kantonalni sud'.

**Can another act make a rule dead?** Yes, where the rule's own condition takes its content from that act: the certified BIH-0578 and BIH-0881 are offences that refer to an article of
another law. Here the condition 'question put by a court' takes it from čl. IV.C.10 st. 4. So the outside cause is no reason to reject.

**Why it is no dead rule.** A rule is dead only if its conditions never hold. Čl. 39 st. 2 is one rule with one consequence, and its three courts are joined by 'или': one is enough. A
question of the Supreme Court or of a cantonal court meets it (`not_dead`). The words 'Суд за људска права' are an item of the list that no longer adds a case
(`item_adds_nothing`, `item_alone_empty`): obsolete, not defective. An item with a consequence of its own, such as one point in a list of offences, would be another matter.

**Limit.** That the item had cases while the provisions on that court applied (`item_live_before`) is what the law of 1995 assumes. The constitutional text of that time is not in
`corpus/`. The result does not rest on it.
-/

namespace BihLaw.Findings.Bih3755

/-- The courts čl. 39 st. 2 names. -/
inductive Court where
  | supreme
  | humanRights
  | cantonal
  deriving DecidableEq, Repr

/-- A constitutional question before the Constitutional Court. -/
structure Question where
  putBy : Court
  /-- the constitutional provisions on the Human Rights Court still apply (čl. IX.11e) -/
  hrProvisionsApply : Bool
  deriving DecidableEq, Repr

/-- Who may put a question: čl. IV.C.10 st. 4, and the Human Rights Court only while the provisions on it applied. -/
def Entitled (q : Question) : Prop :=
  q.putBy = .supreme ∨ q.putBy = .cantonal ∨ (q.putBy = .humanRights ∧ q.hrProvisionsApply = true)

/-- Čl. 39 st. 2 (quoted above), for the courts `named` and at a time given by `now`. Conditions encoded: the Constitutional Court decides a question put by a named court that may
put one. Conduct: whether all sides of the proceedings before that court are parties. -/
def partiesRule (named : Court → Prop) (now : Question → Prop) : Norm Question Bool :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 6/95, 37/03", article := "čl. 39 st. 2" }
    scope := fun q => named q.putBy ∧ Entitled q ∧ now q
    deontic := .duty fun _ allSidesAreParties => allSidesAreParties = true }

/-- 'Врховни суд …, Суд за људска права или кантонални суд' -/
def asPrinted (c : Court) : Prop := c = .supreme ∨ c = .humanRights ∨ c = .cantonal

/-- Today: the provisions on the Human Rights Court no longer apply. -/
def today (q : Question) : Prop := q.hrProvisionsApply = false

/-- The rule. -/
def rule : Norm Question Bool := partiesRule asPrinted today

/-- The rejection: a question of a cantonal court meets every condition today. -/
theorem not_dead : ¬ DeadRule rule :=
  not_deadRule_of_scope (s := ⟨.cantonal, false⟩) ⟨Or.inr (Or.inr rfl), Or.inr (Or.inl rfl), rfl⟩

/-- Taken alone, the item 'Суд за људска права' has no case today. -/
theorem item_alone_empty : DeadRule (partiesRule (· = .humanRights) today) := by
  rintro ⟨c, b⟩ ⟨hc, he, ht⟩
  have hc' : c = .humanRights := hc
  subst hc'
  rcases he with h | h | ⟨_, h⟩
  · exact Court.noConfusion h
  · exact Court.noConfusion h
  · exact Bool.noConfusion (ht.symm.trans h)

/-- With the item struck out the rule governs the same questions. -/
theorem item_adds_nothing (q : Question) :
    rule.scope q ↔ (partiesRule (fun c => c = .supreme ∨ c = .cantonal) today).scope q := by
  constructor
  · rintro ⟨h, he, ht⟩
    refine ⟨?_, he, ht⟩
    rcases h with h | h | h
    · exact Or.inl h
    · exact absurd ⟨h, he, ht⟩ (item_alone_empty q)
    · exact Or.inr h
  · rintro ⟨h, he, ht⟩
    exact ⟨h.elim Or.inl fun h => Or.inr (Or.inr h), he, ht⟩

/-- Control: while the provisions on that court applied, the item had cases. -/
theorem item_live_before : ¬ DeadRule (partiesRule (· = .humanRights) fun q => q.hrProvisionsApply = true) :=
  not_deadRule_of_scope (s := ⟨.humanRights, true⟩) ⟨rfl, Or.inr (Or.inr ⟨rfl, rfl⟩), rfl⟩

end BihLaw.Findings.Bih3755
