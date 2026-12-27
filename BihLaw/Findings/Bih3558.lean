import BihLaw.Findings.Bih3555

/-!
# BIH-3558 (rejected): appeal to the Court of BiH against a decision of the Central Election Commission, 15 days from its adoption (Zakon o Sudu BiH čl. 23 st. 3) or two days from its receipt (Izborni zakon BiH čl. 6.9 st. 1)

Formalized in MH-2438. The two days are the later rule: settled for the Izborni zakon.

**Dates.**
* Čl. 23 st. 3 is čl. 62 st. 3 of 29/00 and 16/02, word for word; 16/02 (11. 7. 2002) entered into force on 19. 7. 2002. 61/04, čl. 16, changed the name of the
  deciding body in st. 1, 2 and 4 (in force 6. 1. 2005), not st. 3. 74/09 corrected a reference in st. 1.
* Izborni zakon 23/01, čl. 6.12, had 'pet (5) dana od donošenja odluke'; 20/04 made it ten days from receipt. 24/06 rewrote chapter 6; its čl. 6.9: 'Žalba se podnosi Apelacionom odjelu Suda Bosne i Hercegovine
  u roku od dva dana od dana prijema odluke Centralne izborne komisije BiH.' Published 3. 4. 2006, in force on the eighth day (čl. 106): 11. 4. 2006.
* 33/08, čl. 50, added ', kojom je odlučeno o primjeni ovog Zakona'. The consolidated text of May 2024 prints this limit only in st. 3; it is encoded.

Modelling choices.
* Čl. 23 covers decisions of any body in an election matter, čl. 6.9 those of the Commission alone. The scopes may cross (a Commission decision that breaches no election rule), so
  the proof does not rest on *lex specialis*: the date is enough.
* Čl. 23 st. 1 leaves out decisions open to another regular appeal ('ako to nije predmet druge redovne žalbe'). If čl. 6.9 is such an appeal, nothing collides
  (`no_collision_if_other_appeal`); the rejection holds either way.
-/

namespace BihLaw.Findings.Bih3558

open BihLaw
open BihLaw.Findings.Bih3555 (courtLaw settled_of_later)

/-- An appeal in an election matter. Days are counted on one calendar. -/
structure Case where
  /-- The decision is one of the Central Election Commission. -/
  byCommission : Bool
  /-- It applies the Izborni zakon (33/08 čl. 50). -/
  appliesElectionLaw : Bool
  /-- It is about a breach of the election law or the Commission's rules (law on the Court čl. 9 st. 2 tač. a). -/
  electionBreach : Bool
  /-- It is open to another regular appeal (čl. 23 st. 1). -/
  otherAppeal : Bool
  adopted : Nat
  received : Nat
  deriving Repr

/-- Čl. 23 st. 3: 'Žalba se ulaže u roku od 15 dana od dana donošenja odluke posljednje instance.' Conditions from st. 1: a decision of any body, 'u smislu člana 9.
stav (2) tačka a), ako to nije predmet druge redovne žalbe'. The conduct is the day of the appeal. -/
def fifteenDays : Norm Case Nat :=
  { source := courtLaw "čl. 23 st. 3"
    enacted := 20020719
    scope := fun s => s.electionBreach = true
    exceptions := [{ source := courtLaw "čl. 23 st. 1", holds := fun s => s.otherAppeal = true }]
    deontic := .permission fun s day => s.adopted ≤ day ∧ day ≤ s.adopted + 15 }

/-- Čl. 6.9 st. 1: 'Žalba se podnosi Apelacionom odjelu Suda Bosne i Hercegovine u roku od dva dana od dana prijema odluke Centralne izborne komisije BiH.' -/
def twoDays : Norm Case Nat :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
        gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
        article := "čl. 6.9 st. 1" }
    enacted := 20060411
    scope := fun s => s.byCommission = true ∧ s.appliesElectionLaw = true
    deontic := .duty fun s day => day ≤ s.received + 2 }

/-- A decision of the Commission adopted and received on day 0. -/
def decision : Case :=
  { byCommission := true, appliesElectionLaw := true, electionBreach := true, otherAppeal := false, adopted := 0, received := 0 }

/-- An appeal on the tenth day is in time under one law and late under the other. -/
theorem collide : Collide fifteenDays twoDays decision := by
  refine ⟨⟨rfl, fun e he hs => ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, 10, by decide, by decide⟩
  simp only [fifteenDays, List.mem_singleton] at he
  subst he
  exact absurd hs (by decide)

theorem no_collision_if_other_appeal (s : Case) (h : s.otherAppeal = true) : ¬ Collide fifteenDays twoDays s :=
  fun hc => hc.1.2 _ (List.Mem.head _) h

/-- *Lex posterior*: the two days prevail. -/
theorem settled : Settled twoDays fifteenDays :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => Bool.noConfusion (h.1 { decision with byCommission := false } rfl).1) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine : ¬ GenuineConflict fifteenDays twoDays :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inr settled) h

/-- The result is the same if čl. 23 is dated by 61/04, the last law that changed the article. -/
theorem settled_if_dated_2005 : Settled twoDays { fifteenDays with enacted := 20050106 } :=
  settled_of_later rfl rfl ⟨rfl, rfl, by decide, by decide, by decide⟩
    (fun h => Bool.noConfusion (h.1 { decision with byCommission := false } rfl).1) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3558
