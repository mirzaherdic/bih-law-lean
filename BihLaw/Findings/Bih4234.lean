import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-4234: solitary confinement for a serious breach outside items 1 to 8: allowed (house rules of the prison in Sarajevo čl. 74 st. 2 b) vs only for items 1 to 8 (FBiH law on the execution of sanctions čl. 96 st. 4)

Formalized in MH-3683. Bylaw: Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo (broj 01-02-275-3/24 of 4. 10. 2024).
Law: Zakon o izvršenju krivičnih sankcija u FBiH (44/98, 42/99, 12/09, 42/11, 39/24).

* House rules čl. 71: 'Teški disciplinski prekršaji su propisani članom 93. Zakona o izvršenju krivičnih sankcija u F BiH.'
* čl. 74 st. 2: 'Za teške disciplinske prekršaje mogu se izreći disciplinske kazne: a) Novčana kazna, b) Upućivanje u samicu do dvadeset dana.'
* čl. 77 st. 3 (as the law's čl. 98 st. 1): no solitary confinement that endangers the prisoner's health.
* Law čl. 93 st. 4 lists nineteen serious breaches, among them '16) međusobna preprodaja ili trampa bilo kakvih stvari, krađa, kockanje, …'
* čl. 96 st. 4: 'Disciplinska kazna upućivanja u samicu može se izreći samo za disciplinske prekršaje iz stava 4. tač. 1. do 8. člana 93. ovog zakona.'
* čl. 95: a new criminal offence in prison, punishable by a fine or up to one year, is met 'kaznom predviđenom za teški disciplinski prekršaj'.

**Does the law leave this to house rules?** They may regulate 'postupak za izricanje' and 'uvjeti i način izvršenja izrečenih disciplinskih kazni'
(čl. 100 st. 1) and name further serious breaches (čl. 93 st. 4 item 19), not which penalty goes with which breach; an act under item 19 is itself outside items 1 to 8.

**Readings.** `.asWritten`: čl. 74 st. 2 is the house rules' own rule on penalties, for every serious breach. `.withinLaw`: it repeats the law's
čl. 96 st. 2, beside which st. 4 goes on applying; then nothing collides (`no_collision_within_law`). Against it: čl. 74 copies st. 1, 2 and 3 of
čl. 96 and leaves out st. 4, and does not refer to the law, as čl. 71 does.

**Priority.** A law and a bylaw issued under it (čl. 100): no reconciling rule reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih4234

structure Breach where
  /-- The items of čl. 93 st. 4 the act falls under (1 to 19). -/
  items : List Nat
  /-- čl. 95: the act is a new criminal offence punishable by a fine or up to one year in prison. -/
  newOffence : Bool
  /-- Solitary confinement would endanger the prisoner's health. -/
  healthAtRisk : Bool
  deriving Repr

inductive Penalty where
  | reprimand
  | publicReprimand
  | fine
  | solitary (days : Nat)
  deriving DecidableEq, Repr

inductive Reading where
  | asWritten
  | withinLaw
  deriving DecidableEq, Repr

/-- A serious breach: some item of čl. 93 st. 4. -/
def Serious (s : Breach) : Prop := ∃ i ∈ s.items, 1 ≤ i ∧ i ≤ 19

/-- A breach of items 1 to 8. -/
def OneToEight (s : Breach) : Prop := ∃ i ∈ s.items, 1 ≤ i ∧ i ≤ 8

/-- House rules čl. 74 st. 2 with čl. 71 and 77 st. 3. Condition: a serious breach. -/
def houseRules (r : Reading) : Norm Breach Penalty :=
  { source := { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
                gazette := "not in the gazette: broj 01-02-275-3/24 of 4. 10. 2024", article := "čl. 74 st. 2" }
    scope := Serious
    deontic := .permission fun s p =>
      p = .fine ∨ ∃ d, p = .solitary d ∧ d ≤ 20 ∧ s.healthAtRisk = false ∧ (r = .withinLaw → OneToEight s) }

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24", article }

/-- čl. 95, quoted above. It may open solitary confinement for a new offence outside items 1 to 8, so it is written as an exception, in favour of no
conflict. -/
def offenceInPrison : Exception Breach := { source := lawSrc "čl. 95", holds := fun s => s.newOffence = true }

/-- Law čl. 96 st. 4. 'Samo': a limit for every disciplinary breach, so no condition of its own; solitary confinement only for items 1 to 8. -/
def law : Norm Breach Penalty :=
  { source := lawSrc "čl. 96 st. 4"
    enacted := 19981201
    scope := fun _ => True
    exceptions := [offenceInPrison]
    deontic := .duty fun s p => ∀ d, p = .solitary d → OneToEight s }

/-- Prisoners gamble among themselves: item 16 and no other. No criminal offence, no risk to health. -/
def witness : Breach := { items := [16], newOffence := false, healthAtRisk := false }

theorem law_applies {s : Breach} (h : s.newOffence = false) : law.applies s := by
  refine ⟨trivial, ?_⟩
  intro e he hs
  simp only [law, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (h.symm.trans hs)

/-- Every serious breach outside items 1 to 8 that is no new offence, with no risk to health: items 9 to 19, also those the house rules add. -/
theorem genuine_outside_one_to_eight {s : Breach} (hs : Serious s) (h8 : ¬ OneToEight s) (ho : s.newOffence = false)
    (hh : s.healthAtRisk = false) : GenuineConflictAt (houseRules .asWritten) law s :=
  ⟨⟨Norm.applies_of_no_exceptions rfl hs, law_applies ho, .solitary 20,
      Or.inr ⟨20, rfl, Nat.le_refl _, hh, fun h => Reading.noConfusion h⟩, fun h => h8 (h 20 rfl)⟩,
    unsettled_of_rank_ne (by simp [houseRules, law, lawSrc]) (fun h => h) (fun h => h)⟩

/-- The house rules let the commission send the witness to solitary confinement; the law forbids it. -/
theorem conflict : GenuineConflict (houseRules .asWritten) law :=
  ⟨witness, genuine_outside_one_to_eight ⟨16, by decide, by decide, by decide⟩
    (by simp [OneToEight, witness]) rfl rfl⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails law (houseRules .asWritten) witness :=
  (superior_beats_posterior (a := law) (b := houseRules .asWritten) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (law_applies rfl) (Norm.applies_of_no_exceptions rfl ⟨16, by decide, by decide, by decide⟩)).2

/-- Control, the reading not taken: čl. 74 st. 2 is an incomplete copy beside which the law's st. 4 goes on applying. -/
theorem no_collision_within_law (s : Breach) : ¬ Collide (houseRules .withinLaw) law s := by
  intro ⟨_, _, p, hp, hn⟩
  apply hn
  intro d hd
  rcases hp with hf | ⟨_, _, _, _, h⟩
  · rw [hf] at hd; exact Penalty.noConfusion hd
  · exact h rfl

/-- Control: for a breach of items 1 to 8 both allow solitary confinement. -/
theorem no_collision_one_to_eight (r : Reading) (s : Breach) (h : OneToEight s) : ¬ Collide (houseRules r) law s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ _ => h

/-- Control: for a new criminal offence čl. 95 takes the case out of st. 4 on the reading most in favour of the house rules. -/
theorem no_collision_new_offence (r : Reading) (s : Breach) (h : s.newOffence = true) : ¬ Collide (houseRules r) law s :=
  not_collide_of_defeated_right ⟨offenceInPrison, by simp [law], h⟩

end BihLaw.Findings.Bih4234
