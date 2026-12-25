import BihLaw.Defeasible

/-!
# BIH-1986: the fine for the responsible person of a federal extra-budgetary user that borrows without consent: 5.000–20.000 KM (FBiH budget law čl. 103 tač. 4) vs 1.500–3.000 KM (FBiH debt law čl. 89 st. 2)

Formalized in MH-1429. "B": Zakon o budžetima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 102/13 … 6/26; the amendments
applied in `corpus/`). "D": Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (45/25).

* B čl. 103: 'Novčanom kaznom u iznosu od 5.000 KM do 20.000 KM bit će kažnjeno za prekršaj odgovorno lice budžetskog korisnika, odgovorno
  lice vanbudžetskog fonda, nosilac izvršne vlasti kantona, grada ili općine, nadležan za budžet ili drugo odgovorno lice ako: …
  4. postupak zaduženja provedu suprotno čl. od 67. do 70. ovog zakona,' (the amounts from 91/15).
* B čl. 67 st. 2 (from 6/26): 'Vanbudžetski korisnici mogu se zadužiti pod uslovima propisanim Zakonom o dugu, zaduživanju i garancijama u
  Federaciji Bosne i Hercegovine, u skladu s propisima koji uređuju njihovo poslovanje.'
* D čl. 15 st. 1: 'bez prethodne pisane saglasnosti Federalnog ministarstva finansija ne mogu se zaduživati: … b) federalni vanbudžetski korisnici'.
* D čl. 89 st. 1: an extra-budgetary user is fined 'ako zaključi ugovor o kreditu, zajmu i finansijskom lizingu bez prethodne pisane
  saglasnosti'; st. 2: 'novčanom kaznom u iznosu od 1.500 KM do 3.000 KM kaznit će se i odgovorno lice vanbudžetskog korisnika, …'.
* B čl. 2 tač. 55 and D čl. 2 item 43 define the extra-budgetary user alike.

**Whom čl. 103 reaches.** It names the responsible persons of budget users and funds and ends with 'ili drugo odgovorno lice'. Tač. 4
fines breaches of čl. 67 to 70, and čl. 67 st. 2 and 68 st. 2 bind extra-budgetary users, so the closing words take in their responsible
persons. If they did not, nothing would collide (`apart_if_not_covered`); so too if 'postupak zaduženja' meant only the borrowing of the
Federation, cantons, cities and municipalities.

**One offence.** `docs/method/conflicts.md`, "Two fine ranges for one act": both laws are of one body, the Parliament of the Federation, and
B čl. 67 st. 2 has no content here but D's condition. The same rule is stated twice, so there is one misdemeanour and one fine. As two
misdemeanours each range would bound its own fine (`no_collision_if_two`).

**Mitigation.** Zakon o prekršajima (63/14, 19/25) čl. 19 lets a fine go below the minimum in mitigating circumstances. The witness has none
(`meet_if_mitigated`).

**Priority.** D is later and its norm is the narrower. B čl. 105 says: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti sa ovim
zakonom, primjenjivat će se ovaj zakon.' It is not limited to earlier laws, and Parliament rewrote B čl. 67 by 6/26, after D, leaving
čl. 103 and 105 as they were. The rules point opposite ways, as with a federal law later than the Zakon o prekršajima (BIH-1600). D čl. 91
st. 1 orders other regulations to be aligned within 180 days; it does not say which applies until then. If čl. 105 did not reach later
laws, D would prevail (`settled_if_clause_not_prospective`).
-/

namespace BihLaw.Findings.Bih1986

/-- Whose responsible person it is. -/
inductive Body where
  | budgetUser
  | extraBudgetaryFund
  /-- The Federation, a canton, a city or a municipality. -/
  | government
  /-- B čl. 2 tač. 55; D čl. 2 item 43. -/
  | extraBudgetaryUser
  /-- Outside B čl. 67 to 70 and D čl. 89 st. 1. -/
  | unrelated
  deriving DecidableEq, Repr

/-- Borrowing before the misdemeanour court. -/
structure Case where
  body : Body
  /-- A contract on a credit, a loan or financial leasing was concluded. -/
  contract : Bool
  /-- The prior written consent of the authority of D čl. 15 to 17 was given. -/
  consent : Bool
  /-- The borrowing breaches B čl. 67 to 70 in another way (above the yearly total of čl. 68, …). -/
  otherBreach : Bool
  /-- No serious consequences, and mitigating circumstances (Zakon o prekršajima čl. 19). -/
  mitigated : Bool
  deriving Repr

/-- The fine imposed on the responsible person for the borrowing, in KM. -/
abbrev FineKM := Nat

/-- B čl. 103 tač. 4 with čl. 67 to 70 (quoted above). Conditions: a responsible person of a body those articles bind; borrowing contrary to
them, which includes borrowing without the consent D asks for. Compliant: 5.000 to 20.000 KM, the floor falling away under čl. 19.
Čl. 105 gives it priority over other laws. -/
def budgetLawFine : Norm Case FineKM :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 103 tač. 4" }
    enacted := 20151128
    scope := fun s => s.body ≠ .unrelated ∧ ((s.contract = true ∧ s.consent = false) ∨ s.otherBreach = true)
    overrides := fun src => src.act ≠ "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    deontic := .duty fun s c => (s.mitigated = true ∨ 5000 ≤ c) ∧ c ≤ 20000 }

/-- D čl. 89 st. 2 with st. 1 and čl. 15 to 17 (quoted above). Conditions: the responsible person of an extra-budgetary user; a contract on a
credit, a loan or financial leasing without the prior written consent. (The loss-making public companies and the legal persons with a
guaranteed debt, whom st. 1 also names, are not modelled: B čl. 67 to 70 do not bind them.) Compliant: 1.500 to 3.000 KM, the floor falling
away under čl. 19. -/
def debtLawFine : Norm Case FineKM :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 45/25", article := "čl. 89 st. 2" }
    enacted := 20250626
    scope := fun s => s.body = .extraBudgetaryUser ∧ s.contract = true ∧ s.consent = false
    deontic := .duty fun s c => (s.mitigated = true ∨ 1500 ≤ c) ∧ c ≤ 3000 }

/-- The director of a federal extra-budgetary user signs a loan contract without the written consent of the Federal Ministry of Finance;
nothing speaks for mitigation. -/
def witness : Case := { body := .extraBudgetaryUser, contract := true, consent := false, otherBreach := false, mitigated := false }

/-- B čl. 105 points to the budget law. -/
theorem clause_for_budget_law : PrevailsBy .express budgetLawFine debtLawFine :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- *Lex posterior* points to the debt law. -/
theorem later_debt_law : PrevailsBy .posterior debtLawFine budgetLawFine :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- So does *lex specialis*. -/
theorem special_debt_law : PrevailsBy .specialis debtLawFine budgetLawFine :=
  ⟨rfl, rfl, fun _ ⟨hb, hc, hs⟩ => ⟨fun h => Body.noConfusion (hb.symm.trans h), Or.inl ⟨hc, hs⟩⟩,
    { witness with body := .government }, ⟨fun h => Body.noConfusion h, Or.inl ⟨rfl, rfl⟩⟩, fun h => Body.noConfusion h.1⟩

theorem unsettled : ¬ Settled budgetLawFine debtLawFine ∧ ¬ Settled debtLawFine budgetLawFine :=
  ⟨fun h => h.2 .posterior later_debt_law, fun h => h.2 .express clause_for_budget_law⟩

/-- For the director's loan without consent the budget law prescribes at least 5.000 KM and the debt law at most 3.000 KM. The later and
special law and the priority clause of the budget law point opposite ways. -/
theorem conflict : GenuineConflict budgetLawFine debtLawFine := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Body.noConfusion h, Or.inl ⟨rfl, rfl⟩⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩, unsettled⟩
  intro c ⟨⟨h1, _⟩, _, h2⟩
  cases h1 with
  | inl h => exact Bool.noConfusion h
  | inr h => exact absurd (Nat.le_trans h h2) (by decide)

/-- Where čl. 19 of the Zakon o prekršajima applies, 3.000 KM honours both. -/
theorem meet_if_mitigated (s : Case) (h : s.mitigated = true) : ¬ Collide budgetLawFine debtLawFine s :=
  fun ⟨_, _, hc⟩ => hc 3000 ⟨⟨Or.inl h, by decide⟩, Or.inl h, by decide⟩

/-- If čl. 103 did not reach extra-budgetary users, no case would fall under both. -/
theorem apart_if_not_covered (s : Case) :
    ¬ Collide { budgetLawFine with scope := fun s => s.body ≠ .extraBudgetaryUser ∧ budgetLawFine.scope s } debtLawFine s :=
  fun ⟨ha, hb, _⟩ => ha.1.1 hb.1.1

/-- If these were two misdemeanours, a fine set for each would honour both ranges. -/
theorem no_collision_if_two : ∃ c d : FineKM, (5000 ≤ c ∧ c ≤ 20000) ∧ 1500 ≤ d ∧ d ≤ 3000 :=
  ⟨5000, 3000, by decide⟩

/-- If B čl. 105 did not bind a later legislator, the debt law would prevail. -/
theorem settled_if_clause_not_prospective :
    Settled debtLawFine { budgetLawFine with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, later_debt_law⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hp.2.2.2.elim fun t ⟨hb, ha⟩ => ha (special_debt_law.2.2.1 t hb)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih1986
