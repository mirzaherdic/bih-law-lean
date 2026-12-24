import BihLaw.Defeasible

/-!
# BIH-1739 (rejected): a registrar who does not give data for the renewal of the registers: 200–2.500 KM as a responsible person (FBiH Zakon o matičnim knjigama čl. 74 st. 1 tač. 14, st. 2) vs 50–300 KM as an official (čl. 75 st. 1 tač. 11)

Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14; 80/14 applied in the corpus). Formalized in MH-1271.

* Čl. 74 st. 1: 'Novčanom kaznom u iznosu od 200,00 KM do 2.500,00 KM bit će kažnjeno za prekršaj odgovorno lice u organu uprave ako: … 14) ne
  da podatke potrebne za obnavljanje matičnih knjiga koji su im poznati ili njima raspolaže ili posjeduje ispravu o tim činjenicama (član 70.
  stav 3.);' St. 2: 'Odgovorno lice iz stava 1. ovog člana je općinski načelnik ili gradonačelnik, odnosno lice koje neposredno rukovodi organom
  uprave općine i grada nadležnim za matične knjige ili matičar, ako on nije izvršio obaveze iz svoje nadležnosti utvrđene ovim zakonom.'
* Čl. 75 st. 1: 'Novčanom kaznom u iznosu od 50,00 KM do 300,00 KM bit će kažnjen za prekršaj građanin ili službeno lice organa uprave ako: …
  11) ne da podatke potrebne za obnavljanje matičnih knjiga koji su mu poznati ili njima raspolaže ili posjeduje ispravu o tim činjenicama
  (član 70. stav 3.).'
* Čl. 9 st. 1: the registers are kept in the administrative body by 'službena lica sa posebnim ovlaštenjem - matičar'.

**One misdemeanour.** Both points punish the breach of čl. 70 st. 3 by the same omission of the same person, so Zakon o prekršajima (63/14) čl. 24
has nothing to join (`docs/method/conflicts.md`, "Two fine ranges for one act"), and the ranges collide (`collide`).

**Why it is no defect.** Čl. 75 speaks of any citizen or official of an administrative body. Čl. 74 st. 2 picks out of the officials the head of
the body and the registrar who did not carry out duties of their own competence. Every registrar is such an official (čl. 9 st. 1), and
other officials remain who are no responsible persons. So čl. 74 is strictly narrower and prevails (`settled`): the registrar is
fined 200–2.500 KM, the clerk of another office 50–300 KM.

Modelling choices.
* The persons of čl. 74 st. 2 are different persons, so they are compared one by one (MH-1247). `settled` holds for any list `who` made of
  officials and without the ordinary official: the registrar alone, with the head of the body, and with the mayor, if a mayor counts as an
  official of the administrative body (`Role.official`). The candidate is about the registrar, for whom that question does not arise.
* 'Ako on nije izvršio obaveze iz svoje nadležnosti' is a condition of čl. 74 only, and narrows it further.
* As in BIH-0096 the higher range is the permission, the lower the duty.
-/

namespace BihLaw.Findings.Bih1739

open BihLaw

/-- Who did not give the data. -/
inductive Role where
  | mayor
  | headOfBody
  | registrar
  | otherOfficial
  | citizen
  deriving DecidableEq, Repr

/-- An official of an administrative body. -/
def Role.official : Role → Prop
  | .citizen => False
  | _ => True

/-- A person asked for data for the renewal of a register. -/
structure Case where
  role : Role
  /-- knows or has the data, or holds a document on them -/
  hasData : Bool
  /-- did not give them -/
  withheld : Bool
  /-- giving them was a duty of the person's own competence under this law -/
  ownCompetence : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14", article }

/-- Čl. 74 st. 1 tač. 14 with st. 2 (quoted above), for the persons `who` of st. 2. Conditions encoded: such a person, who has the data and
does not give them, in breach of a duty of the person's own competence. Allowed: 200 to 2.500 KM. -/
def responsible (who : Role → Prop) : Norm Case Nat :=
  { source := src "čl. 74 st. 1 tač. 14"
    scope := fun s => who s.role ∧ s.hasData = true ∧ s.withheld = true ∧ s.ownCompetence = true
    deontic := .permission fun _ c => 200 ≤ c ∧ c ≤ 2500 }

/-- Čl. 75 st. 1 tač. 11 (quoted above). Conditions encoded: a citizen or an official, who has the data and does not give them.
Compliant: 50 to 300 KM. -/
def individual : Norm Case Nat :=
  { source := src "čl. 75 st. 1 tač. 11"
    scope := fun s => (s.role = .citizen ∨ s.role.official) ∧ s.hasData = true ∧ s.withheld = true
    deontic := .duty fun _ c => 50 ≤ c ∧ c ≤ 300 }

/-- A registrar with a document needed to renew a destroyed register who does not hand it over. -/
def registrar : Case := { role := .registrar, hasData := true, withheld := true, ownCompetence := true }

/-- An official of another office who does the same. -/
def clerk : Case := { registrar with role := .otherOfficial }

/-- The ranges do collide for the registrar: 1.000 KM. -/
theorem collide : Collide (responsible (· = .registrar)) individual registrar :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr trivial, rfl, rfl⟩,
    1000, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem more_specific (who : Role → Prop) (hoff : ∀ r, who r → r.official) (hother : ¬ who .otherOfficial) :
    MoreSpecific (responsible who) individual :=
  ⟨fun _ h => ⟨Or.inr (hoff _ h.1), h.2.1, h.2.2.1⟩, clerk, ⟨Or.inr trivial, rfl, rfl⟩, fun h => hother h.1⟩

/-- *Lex specialis* within the act: the responsible person is fined under čl. 74. -/
theorem settled (who : Role → Prop) (hoff : ∀ r, who r → r.official) (hother : ¬ who .otherOfficial) :
    Settled (responsible who) individual :=
  settled_specialis_within_act rfl rfl rfl (more_specific who hoff hother) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- In particular the registrar. -/
theorem registrar_settled : Settled (responsible (· = .registrar)) individual := by
  refine settled _ ?_ ?_
  · intro r hr
    subst hr
    trivial
  · intro h
    exact Role.noConfusion h

/-- The rejection, for the registrar. -/
theorem not_genuine : ¬ GenuineConflict (responsible (· = .registrar)) individual :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl registrar_settled) h

/-- The same for the whole list of čl. 74 st. 2, a mayor counted as an official. -/
theorem not_genuine_whole_list :
    ¬ GenuineConflict (responsible fun r => r = .mayor ∨ r = .headOfBody ∨ r = .registrar) individual := by
  intro ⟨_, h⟩
  refine not_genuine_of_settled (Or.inl (settled _ ?_ ?_)) h
  · intro r hr
    rcases hr with h | h | h <;> exact h ▸ trivial
  · intro h
    rcases h with h | h | h <;> exact Role.noConfusion h

end BihLaw.Findings.Bih1739
