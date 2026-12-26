import BihLaw.Defeasible

/-!
# BIH-3299: Candidate for head or acting head of a school in Unsko-sanski kanton charged with an offence punishable by three months to five years: may not perform the duty once the indictment is confirmed (Zakon o osnovnom odgoju i obrazovanju čl. 138 st. 12 tač. c, Zakon o srednjem obrazovanju čl. 145 st. 12 tač. c) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2333, on the model of BIH-2146. Cantonal acts: Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26); Zakon o srednjem obrazovanju
(Službeni glasnik Unsko-sanskog kantona 29/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20), an unofficial
consolidation in `corpus/`.

This module also holds what BIH-3300, 3301, 3310 and 3311 share: the person, the decision, the readings of čl. 19, its norm and the lemmas.

* čl. 138 st. 12: 'Dužnost direktora i vršioca dužnosti direktora ne može vršiti lice: … c) protiv kojeg je potvrđena optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih
  djela za koja se odredbama važećeg Krivičnog zakona Bosne i Hercegovine i Krivičnog zakona Federacije Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više.'
* čl. 145 st. 12 tač. c: the same for secondary schools ('izrečena osuđujuća pravosnažna presuda').
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove posljedice, ako ovim zakonom nije
  drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice
  nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.'
* ZKP čl. 2 st. 2: 'Prije donošenja pravomoćne presude osumnjičeni, odnosno optuženi može biti ograničen u svojoj slobodi i drugim pravima, samo pod uvjetima koje propisuje ovaj zakon.'

**Is a bar on acquiring a post or a permit a 'ograničenje određenih prava'?** Decided once for BIH-3299 to 3311: yes (`Reading.anyRight`).

* The Krivični zakon FBiH (36/03; the ZKP is 35/03) uses the word so: after the punishment convicted persons 'mogu sticati sva prava, osim onih koja su im **ograničena** sigurnosnom mjerom ili
  nastupanjem pravne posljedice osude' (čl. 121 st. 1). A right one may still acquire is thus a right that can be 'ograničeno'.
* It lists the bars themselves under 'zabrana sticanja određenih prava': functions, also in legal persons, occupations and promotion, permits and approvals (čl. 118 st. 2 tač. a, b, c).
* Čl. 19 names no kind of right and leaves the prescribing to other acts ('kad je propisano').

The bar follows from the state of the proceedings alone. Two readings are **not** taken and proved as controls: only rights the person already holds (`Reading.heldRight`: nothing collides for a
candidate, `no_collision_for_candidate_on_narrow_reading`), and a condition of the post outside čl. 19, or a čl. 19 that does not reach cantonal laws on posts and permits (`Reading.outside`:
`no_conflict_if_outside`).

**'Može izreći kazna zatvora u trajanju od tri mjeseca i više'** is read as: the prescribed range reaches three months. If the lowest prescribed punishment were meant, the witness is still a case
(`conflict_if_lowest_punishment`).

**Other grounds.** A refusal for another reason (tač. a and b, st. 1, a better candidate) or because of a final judgment or measure is not one 'because of the proceedings' and honours both laws
(`no_collision_with_other_ground`). The witness has none: the board would otherwise appoint.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on business activities or official duties (ZKP čl. 140a st. 1 tač. a) are written as an exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih3299

/-! ## Shared with BIH-3300, 3301, 3310 and 3311 -/

/-- A person who wants a post or an approval, or holds it, and to whom the cantonal act applies; with the state of criminal proceedings before the courts of the Federation (under the ZKP). -/
structure Person where
  /-- already holds the post, the approval or the weapon; otherwise a candidate or applicant -/
  holds : Bool
  /-- criminal proceedings are started ('pokrenut') -/
  started : Bool
  /-- a criminal investigation is running -/
  investigated : Bool
  /-- 'potvrđena' -/
  indictmentConfirmed : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- a final judgment or a measure is imposed for such an offence -/
  finalJudgment : Bool
  /-- the shortest and the longest prison term prescribed for the offence, in months; the longest is 0 where a fine is the only main punishment -/
  minPrisonMonths : Nat
  maxPrisonMonths : Nat
  /-- the offence is laid down in a criminal code the cantonal provision names -/
  inNamedCode : Bool
  /-- the act of the offence is violence -/
  violent : Bool
  /-- the offence belongs to a group the cantonal provision lists -/
  listed : Bool
  /-- the act does not apply to the person (weapons laws: who carries weapons under the rules of a service) -/
  exempt : Bool
  /-- the act applies, but the general conditions are not checked for this application (weapons laws) -/
  notChecked : Bool
  detained : Bool
  /-- banned by the court from business activities or official duties (ZKP čl. 140a) -/
  restrictedByCourt : Bool
  /-- a ground against the person that lies neither in the proceedings nor in a judgment is given -/
  otherGround : Bool
  deriving Repr

/-- What the competent body decides. -/
inductive Decision where
  /-- the person is appointed, gets the approval, or keeps what they hold -/
  | grant
  /-- refused, or taken away, because of the criminal proceedings -/
  | denyBecauseOfProceedings
  /-- refused, or taken away, on another ground -/
  | denyOnOtherGround
  deriving DecidableEq, Repr

/-- What 'ograničenje određenih prava' in čl. 19 covers. -/
inductive Reading where
  /-- every right another act closes or takes away because of the proceedings, also one still to be acquired (the reading taken) -/
  | anyRight
  /-- only a right the person already holds -/
  | heldRight
  /-- not the cantonal provision at all: a condition of the post or permit, or a matter čl. 19 does not reach -/
  | outside
  deriving DecidableEq, Repr

/-- The decision against this person is a limitation in the sense of čl. 19. -/
def Reading.Limits : Reading → Person → Prop
  | .anyRight, _ => True
  | .heldRight, s => s.holds = true
  | .outside, _ => False

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- A ground that is not the proceedings: a final judgment or measure (which the bars name themselves), or any other. -/
def Other (s : Person) : Prop := s.finalJudgment = true ∨ s.otherGround = true

/-- A cantonal bar. `case`: every condition of the provision, given in each finding with its words. `ex`: exceptions other provisions of the act make. Compliant: the post or permit is refused or taken away, because of the proceedings or on another
ground that is given. -/
def bar (src : Source) (case : Person → Prop) (ex : List (Exception Person) := []) : Norm Person Decision :=
  { source := src, scope := case, exceptions := ex, deontic := .duty fun s d => d = .denyBecauseOfProceedings ∨ (d = .denyOnOtherGround ∧ Other s) }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the confirmation of the indictment. -/
def begun (s : Person) : Bool :=
  if s.maxPrisonMonths ≤ 60 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno'. -/
def otherwiseInZkp : Exception Person :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights (`r`, the reading) is prescribed as a consequence of the proceedings; its time has not come. Compliant: nothing is refused or taken
away because of the proceedings. -/
def notBefore (r : Reading) : Norm Person Decision :=
  { source := zkp "čl. 19"
    scope := fun s => r.Limits s ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .denyBecauseOfProceedings }

/-- No priority rule orders a cantonal bar and čl. 19. -/
theorem unsettled {src : Source} {c : String} (hs : src.jurisdiction = .canton c) (case : Person → Prop) (r : Reading) {ex : List (Exception Person)} :
    ¬ Settled (bar src case ex) (notBefore r) ∧ ¬ Settled (notBefore r) (bar src case ex) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion (hs.symm.trans h)) (fun h => h) (fun h => h)

/-- Every case in which the bar applies, the time of čl. 19 has not come, no court measure is in force, no other ground is given and no exception of the act holds. -/
theorem collision {src : Source} {case : Person → Prop} {ex : List (Exception Person)} {r : Reading} {s : Person} (hc : case s) (hl : r.Limits s) (hb : begun s = false)
    (hd : s.detained = false) (hr : s.restrictedByCourt = false) (hj : s.finalJudgment = false) (ho : s.otherGround = false)
    (hx : ∀ e ∈ ex, ¬ e.holds s := by intro e he; cases he) :
    Collide (bar src case ex) (notBefore r) s :=
  ⟨⟨hc, hx⟩,
    ⟨⟨hl, hb⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h1.elim h2 fun h =>
      h.2.elim (fun h => Bool.false_ne_true (hj.symm.trans h)) (fun h => Bool.false_ne_true (ho.symm.trans h))⟩

/-- The indictment of an applicant for a grave bodily injury (Krivični zakon FBiH čl. 172 st. 1, 'od šest mjeseci do pet godina') is confirmed. No detention, court ban or judgment; no other ground. -/
def applicant : Person :=
  { holds := false, started := true, investigated := false, indictmentConfirmed := true, convicted := false, finalJudgment := false, minPrisonMonths := 6, maxPrisonMonths := 60,
    inNamedCode := true, violent := true, listed := true, exempt := false, notChecked := false, detained := false, restrictedByCourt := false, otherGround := false }

/-- The same person, already in the post or with the approval. -/
def holder : Person := { applicant with holds := true }

/-! ### Controls that hold for every cantonal norm -/

/-- The reading not taken: the bar is a condition of the post or permit, or čl. 19 does not reach it. -/
theorem no_conflict_if_outside (n : Norm Person Decision) : ¬ GenuineConflict n (notBefore .outside) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- The narrower reading not taken, only rights already held: nothing collides for a candidate or applicant. -/
theorem no_collision_for_candidate_on_narrow_reading (n : Norm Person Decision) (s : Person) (h : s.holds = false) : ¬ Collide n (notBefore .heldRight) s :=
  fun ⟨_, hb, _⟩ => Bool.false_ne_true (h.symm.trans hb.1.1)

/-- Where another ground is given, a refusal on it honours both. -/
theorem no_collision_with_other_ground (src : Source) (case : Person → Prop) (r : Reading) (s : Person) (h : Other s) (ex : List (Exception Person) := []) :
    ¬ Collide (bar src case ex) (notBefore r) s :=
  fun ⟨_, _, hc⟩ => hc .denyOnOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (n : Norm Person Decision) (r : Reading) (s : Person) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = true) :
    ¬ Collide n (notBefore r) s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- A person in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (n : Norm Person Decision) (r : Reading) (s : Person) (h : s.detained = true) : ¬ Collide n (notBefore r) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

/-! ## BIH-3299 -/

def primary : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article := "čl. 138 st. 12 tač. c" }

def secondary : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article := "čl. 145 st. 12 tač. c" }

/-- Tač. c (quoted above). Conditions: the indictment is confirmed, or a final judgment or measure imposed; the offence is one of the two codes named; prison of three months or more can be imposed. -/
def Charged (s : Person) : Prop :=
  (s.indictmentConfirmed = true ∨ s.finalJudgment = true) ∧ s.inNamedCode = true ∧ 3 ≤ s.maxPrisonMonths

/-- The witness in words: the indictment of a teacher who applies for the post of head of a primary school is confirmed for a grave bodily injury, punishable by six months to five years. There is no
detention, no ban by the court, no judgment, and the board would otherwise appoint the teacher. Čl. 138 st. 12 closes the duty to the teacher because of the indictment; under ZKP čl. 19 such a
consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (bar primary Charged) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The same for a secondary school. -/
theorem conflict_secondary : GenuineConflict (bar secondary Charged) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- The other reading of the threshold, that the lowest prescribed punishment is three months or more: the conflict stays. -/
theorem conflict_if_lowest_punishment :
    GenuineConflict (bar primary fun s => (s.indictmentConfirmed = true ∨ s.finalJudgment = true) ∧ s.inNamedCode = true ∧ 3 ≤ s.minPrisonMonths) (notBefore .anyRight) :=
  ⟨applicant, collision ⟨Or.inl rfl, rfl, by decide⟩ trivial rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

/-- 'Ne može vršiti' also reaches a head in office, who holds the post: there the collision does not depend on whether čl. 19 covers rights still to be acquired. The act carries it out by the
suspension of čl. 147 st. 1 (secondary schools čl. 154 st. 1), which is BIH-2674; this finding claims the candidate only. -/
theorem conflict_head_in_office_on_narrow_reading : GenuineConflict (bar primary Charged) (notBefore .heldRight) :=
  ⟨holder, collision ⟨Or.inl rfl, rfl, by decide⟩ rfl rfl rfl rfl rfl rfl, unsettled rfl _ _⟩

end BihLaw.Findings.Bih3299
