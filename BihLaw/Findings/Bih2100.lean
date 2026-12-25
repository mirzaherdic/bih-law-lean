import BihLaw.Defeasible

/-!
# BIH-2100: a minor of 14 or more who sues to establish parentage himself (FBiH Porodični zakon)

Text: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05 with 31/14 and the judgment U-22/16 (32/19)
applied in the corpus; the correction 41/05 was not read.

* čl. 271 st. 1: "Dijete koje je navršilo 14 godina i osoba kojoj je ograničena poslovna sposobnost, za koje sud utvrdi da su sposobni shvatiti
  značenje i pravne posljedice svojih radnji, mogu kao stranka ili učesnik u postupku samostalno poduzimati parnične radnje."
* čl. 72 st. 1: "Dijete može podići tužbu radi utvrđivanja materinstva i očinstva." St. 2: for a minor the guardian, or for paternity the mother,
  may file it "u njegovo ime". St. 3: "Maloljetno dijete može podnijeti tužbu iz stava 1. ovog člana ako je steklo poslovnu sposobnost prije
  punoljetstva."
* čl. 157 st. 1 to 3: capacity before majority comes from marriage, or from the court's decision for a parent over 16; čl. 157 st. 5: at 14 a minor
  has only limited capacity.
* čl. 295 st. 1: "Postupak u sporovima radi utvrđivanja ili osporavanja materinstva ili očinstva pokreće se tužbom"; čl. 296: the child is a party.

**The readings.** (1) The bar of čl. 72 st. 3 is the condition 'ako je steklo poslovnu sposobnost': after st. 2 has given the minor's action to a
representative, st. 3 names the one minor who may file it himself. (2) Filing the action is one of the 'parnične radnje' a party takes
(`Citanje.tuzbaJeRadnja`): proceedings are started by it, and čl. 271 st. 1 excepts no act. On the narrower reading `samoUToku` (čl. 271 is on cases
already begun, which st. 3, 'dok one ne izjave da same preuzimaju parnicu', may suggest) the two never collide (`no_collision_samoUToku`).

**No rule decides.** Čl. 271 st. 1 covers every proceeding but only children of 14 and more; čl. 72 st. 3 covers only this action but minors of
any age. Neither is narrower and both are in one act.
-/

namespace BihLaw.Findings.Bih2100

open BihLaw

def pz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

structure Osoba where
  /-- completed years of age -/
  godine : Nat
  /-- čl. 157 st. 1 and 3: acquired by marriage before majority, or by the court's decision as a parent over 16 -/
  sposobnostPrijePunoljetstva : Bool
  /-- čl. 192 st. 2: an adult whose capacity the court limited -/
  ogranicenaSudom : Bool

inductive Postupak where
  /-- čl. 72 st. 1: to establish maternity or paternity -/
  | utvrdjivanjeRoditeljstva
  /-- any other proceedings before the court in which the person is a party or participant -/
  | drugi
  deriving DecidableEq

structure Situation where
  osoba : Osoba
  postupak : Postupak

inductive Radnja where
  /-- filing the action -/
  | tuzba
  /-- an act in proceedings already begun -/
  | uToku
  deriving DecidableEq

inductive Ko where
  /-- the person, independently -/
  | samostalno
  | zastupnik
  deriving DecidableEq

structure Postupanje where
  radnja : Radnja
  ko : Ko

/-- How 'parnične radnje' of čl. 271 st. 1 is read. -/
inductive Citanje where
  /-- filing the action is one of them (the finding's reading) -/
  | tuzbaJeRadnja
  /-- only acts in a case already begun -/
  | samoUToku

def sposobanShvatiti : OpenTerm Osoba :=
  { term := "za koje sud utvrdi da su sposobni shvatiti značenje i pravne posljedice svojih radnji"
    source := pz "čl. 271 st. 1"
    decidedBy := "the court conducting the proceedings"
    why := "the law gives no criteria for the person's understanding; the court determines it for each person" }

/-- čl. 271 st. 1 (quoted above). Conditions: a child who has completed 14 years, or a person of limited capacity; the court finds the person able to
understand. Allowed: independent procedural acts. -/
def cl271 (r : Citanje) : Norm Situation Postupanje :=
  { source := pz "čl. 271 st. 1"
    scope := fun s => ((14 ≤ s.osoba.godine ∧ s.osoba.godine < 18) ∨ s.osoba.ogranicenaSudom = true) ∧ sposobanShvatiti.Holds s.osoba
    deontic := .permission fun _ p => p.ko = .samostalno ∧
      match r with
      | .tuzbaJeRadnja => True
      | .samoUToku => p.radnja = .uToku }

/-- čl. 72 st. 3 with st. 2 (quoted above). Conditions: a minor (under 18, čl. 157 st. 2) without capacity acquired before majority; an action to
establish maternity or paternity. The minor does not file it himself. -/
def cl72 : Norm Situation Postupanje :=
  { source := pz "čl. 72 st. 3"
    scope := fun s => s.osoba.godine < 18 ∧ s.osoba.sposobnostPrijePunoljetstva = false ∧ s.postupak = .utvrdjivanjeRoditeljstva
    deontic := .duty fun _ p => ¬ (p.radnja = .tuzba ∧ p.ko = .samostalno) }

/-- A boy of 16, not married and not a parent. -/
def djecak : Osoba := ⟨16, false, false⟩

/-- **BIH-2100.** A boy of 16 whom the court finds able to understand wants to establish who his father is. Čl. 271 st. 1 lets him take procedural acts
by himself, the filing of the action among them; čl. 72 st. 3 keeps the filing from him, since he has not acquired capacity before majority. -/
theorem conflict (h : Determined [sposobanShvatiti] djecak) : GenuineConflict (cl271 .tuzbaJeRadnja) cl72 := by
  have hd : sposobanShvatiti.Holds djecak := h _ (List.mem_singleton.2 rfl)
  exact ⟨⟨djecak, .utvrdjivanjeRoditeljstva⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl ⟨by decide, by decide⟩, hd⟩, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, rfl⟩,
      ⟨.tuzba, .samostalno⟩, ⟨rfl, trivial⟩, fun k => k ⟨rfl, rfl⟩⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨djecak, .drugi⟩) ⟨Or.inl ⟨by decide, by decide⟩, hd⟩ (fun k => Postupak.noConfusion k.2.2))
      (not_moreSpecific_of (t := ⟨⟨10, false, false⟩, .utvrdjivanjeRoditeljstva⟩) ⟨by decide, rfl, rfl⟩
        (fun k => k.1.elim (fun k => absurd k.1 (by decide)) (fun k => Bool.noConfusion k)))
      (fun _ k => k) (fun _ k => k) (fun _ k => k) (fun _ k => k)⟩

/-! ## Controls -/

/-- On the narrower reading of čl. 271 st. 1 the two never collide. -/
theorem no_collision_samoUToku (s : Situation) : ¬ Collide (cl271 .samoUToku) cl72 s := by
  rintro ⟨_, _, p, ⟨_, hp⟩, hn⟩
  exact hn fun k => Radnja.noConfusion (k.1.symm.trans hp)

/-- A minor who acquired capacity by marriage is under no bar. -/
theorem no_collision_if_capable (r : Citanje) (s : Situation) (h : s.osoba.sposobnostPrijePunoljetstva = true) :
    ¬ Collide (cl271 r) cl72 s :=
  fun k => Bool.noConfusion (h.symm.trans k.2.1.1.2.1)

end BihLaw.Findings.Bih2100
