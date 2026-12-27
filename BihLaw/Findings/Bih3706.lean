import BihLaw.Defeasible

/-!
# BIH-3706: a minor of 14 or more who sues to establish parentage alone (Brčko Porodični zakon čl. 248 st. 1 vs čl. 60 st. 3)

Text: Porodični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 23/07; no amendment found. Formalized in MH-2459.

* čl. 248 st. 1: "Dijete koje je navršilo 14 godina i osoba kojoj je ograničena poslovna sposobnost, za koje sud utvrdi da su sposobni shvatiti
  značenje i pravne posljedice svojih radnji, mogu kao stranka ili sudionik u postupku samostalno poduzimati parnične radnje."
* čl. 60 st. 1: "Tužbu radi utvrđivanja majčinstva i očinstva dijete može podnijeti do navršene 25. godine života." St. 2: "Ako je dijete maloljetno
  ili poslovno nesposobno tužbu u njegovo ime podnosi majka odnosno otac, ako vrše roditeljsko pravo, odnosno staratelj uz saglasnost Organa
  starateljstva." St. 3: "Tužbu iz stava 1 ovog člana može podnijeti i maloljetno dijete, ako je steklo poslovnu sposobnost prije punoljetstva."
* čl. 139 st. 1, 3, 4: capacity before majority comes from marriage, or from the court's decision for a parent over 16; st. 2: majority at 18; st. 5:
  at 14 a minor has only limited capacity.
* čl. 266 st. 1: "Postupak u sporovima radi utvrđivanja ili osporavanja majčinstva ili očinstva se pokreće tužbom"; čl. 267: the child is a party.

**The readings.** (1) The bar of čl. 60 st. 3 is the condition 'ako je steklo poslovnu sposobnost': st. 2 says who files for a minor ('podnosi'), and
st. 3 names the one minor who may file alone; otherwise it would say nothing. (2) Filing the action is one of the 'parnične radnje' a party
takes (`Citanje.tuzbaJeRadnja`): čl. 248 st. 1 excepts no act, and the law on civil procedure (28/18, applied by čl. 245 st. 2) counts 'podnošenje ili
povlačenje tužbe' among the 'radnje u postupku' (čl. 43 st. 1). On the narrower reading `samoUToku` (čl. 248 is on cases already begun, which st. 3, 'dok
one ne izjave da same preuzimaju parnicu', may suggest) the two never collide (`no_collision_samoUToku`).

**No rule decides.** Čl. 248 st. 1 covers every proceeding but only children of 14 and more; čl. 60 st. 3 covers only this action but minors of
any age. Neither is narrower and both are in one act. The law on civil procedure čl. 41 st. 3 (a minor has capacity to sue within the limits of legal
capacity) gives way to the family code and decides nothing here.
-/

namespace BihLaw.Findings.Bih3706

open BihLaw

def pz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Porodični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 23/07", article }

structure Osoba where
  /-- completed years of age -/
  godine : Nat
  /-- čl. 139 st. 1 and 3: acquired by marriage before majority, or by the court's decision as a parent over 16 -/
  sposobnostPrijePunoljetstva : Bool
  /-- a person whose capacity the court limited -/
  ogranicenaSudom : Bool

inductive Postupak where
  /-- čl. 60 st. 1: to establish maternity or paternity -/
  | utvrdjivanjeRoditeljstva
  /-- any other proceedings under the law in which the person is a party or participant (čl. 245 st. 1) -/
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

/-- How 'parnične radnje' of čl. 248 st. 1 is read. -/
inductive Citanje where
  /-- filing the action is one of them (the finding's reading) -/
  | tuzbaJeRadnja
  /-- only acts in a case already begun -/
  | samoUToku

def sposobanShvatiti : OpenTerm Osoba :=
  { term := "za koje sud utvrdi da su sposobni shvatiti značenje i pravne posljedice svojih radnji"
    source := pz "čl. 248 st. 1"
    decidedBy := "the court conducting the proceedings"
    why := "the law gives no criteria for the person's understanding; the court determines it for each person" }

/-- čl. 248 st. 1 (quoted above). Conditions: a child who has completed 14 years, or a person of limited capacity; the court finds the person able to
understand. Allowed: independent procedural acts. -/
def cl248 (r : Citanje) : Norm Situation Postupanje :=
  { source := pz "čl. 248 st. 1"
    scope := fun s => ((14 ≤ s.osoba.godine ∧ s.osoba.godine < 18) ∨ s.osoba.ogranicenaSudom = true) ∧ sposobanShvatiti.Holds s.osoba
    deontic := .permission fun _ p => p.ko = .samostalno ∧
      match r with
      | .tuzbaJeRadnja => True
      | .samoUToku => p.radnja = .uToku }

/-- čl. 60 st. 3 with st. 2 (quoted above). Conditions: a minor (under 18, čl. 139 st. 2) without capacity acquired before majority; an action to
establish maternity or paternity. The minor does not file it alone. -/
def cl60 : Norm Situation Postupanje :=
  { source := pz "čl. 60 st. 3"
    scope := fun s => s.osoba.godine < 18 ∧ s.osoba.sposobnostPrijePunoljetstva = false ∧ s.postupak = .utvrdjivanjeRoditeljstva
    deontic := .duty fun _ p => ¬ (p.radnja = .tuzba ∧ p.ko = .samostalno) }

/-- A boy of 16, not married and not a parent. -/
def djecak : Osoba := ⟨16, false, false⟩

/-- **BIH-3706.** A boy of 16 whom the court finds able to understand wants to establish who his father is. Čl. 248 st. 1 lets him take procedural acts
alone, the filing of the action among them; čl. 60 st. 3 keeps the filing from him, since he has not acquired capacity before majority. -/
theorem conflict (h : Determined [sposobanShvatiti] djecak) : GenuineConflict (cl248 .tuzbaJeRadnja) cl60 := by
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

/-- On the narrower reading of čl. 248 st. 1 the two never collide. -/
theorem no_collision_samoUToku (s : Situation) : ¬ Collide (cl248 .samoUToku) cl60 s := by
  rintro ⟨_, _, p, ⟨_, hp⟩, hn⟩
  exact hn fun k => Radnja.noConfusion (k.1.symm.trans hp)

/-- A minor who acquired capacity by marriage is under no bar. -/
theorem no_collision_if_capable (r : Citanje) (s : Situation) (h : s.osoba.sposobnostPrijePunoljetstva = true) :
    ¬ Collide (cl248 r) cl60 s :=
  fun k => Bool.noConfusion (h.symm.trans k.2.1.1.2.1)

end BihLaw.Findings.Bih3706
