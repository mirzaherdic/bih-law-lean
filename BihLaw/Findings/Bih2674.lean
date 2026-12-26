import BihLaw.Defeasible

/-!
# BIH-2674: School or preschool worker or head in Unsko-sanski kanton charged with an offence punishable by three months to five years: must be suspended when the indictment is confirmed (Zakon o osnovnom odgoju i obrazovanju čl. 122 st. 5, čl. 147 st. 1, Zakon o predškolskom odgoju i obrazovanju čl. 71 st. 2, Zakon o srednjem obrazovanju čl. 135 st. 5, čl. 154 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-1951, on the model of BIH-2146. Cantonal acts: Zakon o osnovnom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26); Zakon o predškolskom odgoju i obrazovanju (Službeni glasnik Unsko-sanskog kantona 5/26); Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP",
Službene novine Federacije BiH 35/03 to 74/20), an unofficial consolidation in `corpus/`.

This module also holds what BIH-2676, 2678, 2679, 2682, 2684 and 2689 share: the person, the measure, the norm of ZKP čl. 19 and the lemmas.

* Zakon o osnovnom odgoju i obrazovanju čl. 122 st. 5: 'U slučaju kada je protiv lica iz stava (1) ovog člana potvrđena optužnica za krivična djela za koja se odredbama važećeg Krivičnog
  zakona Federacije Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više, škola je obavezna donijeti odluku o suspenziji tih lica iz nastavnog procesa do
  okončanja krivičnog postupka.' St. 1 names the holders of leading positions and the teaching, expert and other staff. St. 6: 80 % of the pay is left.
* čl. 147 st. 1: the same for the head ('direktor'), 'do okončanja krivičnog postupka'.
* Zakon o srednjem obrazovanju čl. 135 st. 5 and čl. 154 st. 1: the same two rules for secondary schools. Čl. 135 st. 5 also names 'posebno' some groups of offences, 'kao i djela za koje se
  može izreći kazna zatvora u trajanju od tri mjeseca i više'; only this last alternative is encoded (the groups would only widen the duty).
* Zakon o predškolskom odgoju i obrazovanju čl. 71 st. 2: the same for the staff and the holders of leading positions of a preschool institution. St. 4: 50 % of the pay is left.
* ZKP čl. 19 ('Posljedice pokretanja postupka'): 'Kad je propisano da pokretanje krivičnog postupka ima za posljedicu ograničenje određenih prava, ove posljedice, ako ovim zakonom nije
  drugačije određeno, nastupaju potvrđivanjem optužnice. Ako se radi o krivičnim djelima s propisanom kaznom zatvora do pet godina ili novčanom kaznom kao glavnom kaznom, ove posljedice
  nastupaju od dana kad je donesena osuđujuća presuda, bez obzira na to je li postala pravomoćna.'
* ZKP čl. 2 st. 2: before a final judgment the accused may be limited in rights 'samo pod uvjetima koje propisuje ovaj zakon'.

**Is the suspension a 'posljedica pokretanja postupka'?** Yes, as decided for BIH-2146, 2147 and 2148: it follows from the state of the proceedings alone, nobody weighs the interest of the
school, it lasts until the proceedings end and takes away the work and part of the pay. On the reading **not** taken, a measure of the employer outside čl. 19, nothing collides
(`no_conflict_if_employer_measure`).

**'Može izreći kazna zatvora u trajanju od tri mjeseca i više'** is read as: the prescribed range reaches three months. If it meant that the lowest prescribed punishment is three months, the
witness is still a case of the duty (`conflict_if_lowest_punishment`): its offence carries six months to five years.

**Other grounds.** For the head and for everyone in a preschool institution the acts also order a suspension 'u slučaju kršenja zakona, profesionalne nekompetentnosti ili nemarnosti' (čl. 147
st. 2, čl. 154 st. 2, čl. 71 st. 3), whatever the state of criminal proceedings. A suspension on it honours both laws (`no_collision_with_other_ground`), so the witness has none. An
indictment does not give this ground by itself: that the law was broken is not established by a charge (ZKP čl. 3 st. 1). Čl. 122 and 135 have no such ground.

**'Ako ovim zakonom nije drugačije određeno'**: detention and the court's ban on business activities or official duties (ZKP čl. 140a st. 1 tač. a) are written as an exception of čl. 19.

**Priority.** Two legal orders and no clause of either act on the other: neither the later nor the more special law settles the pair.
-/

namespace BihLaw.Findings.Bih2674

/-! ## Shared with BIH-2676, 2678, 2679, 2682, 2684 and 2689 -/

/-- The post held at the school or preschool institution. -/
inductive Post where
  /-- teaching, expert or other staff -/
  | worker
  /-- 'direktor', 'ravnatelj', with a full mandate -/
  | head
  /-- 'vršilac dužnosti direktora' -/
  | actingHead
  deriving DecidableEq, Repr

/-- A person at an institution to which the cantonal act applies, and the state of criminal proceedings before the courts of the Federation (under the ZKP). -/
structure Person where
  post : Post
  /-- the prosecutor has ordered an investigation -/
  investigationOrdered : Bool
  /-- the investigation is completed (ZKP čl. 240 st. 1) -/
  investigationClosed : Bool
  /-- 'podignuta' -/
  indictmentFiled : Bool
  /-- 'potvrđena' -/
  indictmentConfirmed : Bool
  /-- criminal proceedings are started ('pokrenut') -/
  started : Bool
  /-- the convicting judgment is given, final or not -/
  convicted : Bool
  /-- the offence is one of those the cantonal provision names, alone or by group -/
  listedOffence : Bool
  /-- the shortest and the longest prison term prescribed for the offence, in months; the longest is 0 where a fine is the only main punishment -/
  minPrisonMonths : Nat
  maxPrisonMonths : Nat
  /-- caught in committing the offence -/
  caughtInAct : Bool
  /-- there are grounds to suspect the offence ('osnovi sumnje') -/
  suspected : Bool
  detained : Bool
  /-- banned by the court from business activities or official duties (ZKP čl. 140a) -/
  restrictedByCourt : Bool
  /-- a ground for the measure that does not lie in the criminal proceedings is given (disciplinary proceedings, a breach in running the school, …) -/
  otherGround : Bool
  deriving Repr

/-- What the competent body decides. The measure is the suspension or, for an acting head (BIH-2679), the dismissal from the post. -/
inductive Decision where
  | noMeasure
  /-- because of the criminal proceedings -/
  | becauseOfProceedings
  | onOtherGround
  deriving DecidableEq, Repr

def zkp (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- The usual other ground. -/
def Other (s : Person) : Prop := s.otherGround = true

/-- The measure is taken, because of the proceedings or on another ground that is given (`ground`). -/
def Taken (ground : Person → Prop) (s : Person) (d : Decision) : Prop :=
  d = .becauseOfProceedings ∨ (d = .onOtherGround ∧ ground s)

/-- A cantonal duty to take the measure. `case`: every condition of the provision, given in each finding with its words. `ground`: what else justifies the measure under the act. -/
def order (src : Source) (case ground : Person → Prop) : Norm Person Decision :=
  { source := src, scope := case, deontic := .duty (Taken ground) }

/-- ZKP čl. 19: when consequences of the proceedings have begun. Up to five years or a fine: with the convicting judgment. Otherwise: with the confirmation of the indictment. -/
def begun (s : Person) : Bool :=
  if s.maxPrisonMonths ≤ 60 then s.convicted else s.indictmentConfirmed

/-- 'Ako ovim zakonom nije drugačije određeno'. -/
def otherwiseInZkp : Exception Person :=
  { source := zkp "čl. 140a st. 1 tač. a", holds := fun s => s.detained = true ∨ s.restrictedByCourt = true }

/-- ZKP čl. 19 (quoted above). Conditions: a limitation of rights (`isLimitation`) is prescribed as a consequence of the proceedings (`isConsequence`), both readings of the cantonal measure; its
time has not come. Compliant: the measure is not taken because of the proceedings. -/
def notBefore (isConsequence isLimitation : Prop) : Norm Person Decision :=
  { source := zkp "čl. 19"
    scope := fun s => isConsequence ∧ isLimitation ∧ begun s = false
    exceptions := [otherwiseInZkp]
    deontic := .duty fun _ d => d ≠ .becauseOfProceedings }

/-- No priority rule orders a cantonal duty and čl. 19. -/
theorem unsettled {src : Source} {c : String} (hs : src.jurisdiction = .canton c) (case ground : Person → Prop) (r l : Prop) :
    ¬ Settled (order src case ground) (notBefore r l) ∧ ¬ Settled (notBefore r l) (order src case ground) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion (hs.symm.trans h)) (fun h => h) (fun h => h)

/-- Every case in which the duty applies, the time of čl. 19 has not come, no court measure is in force and no other ground is given. -/
theorem collision {src : Source} {case ground : Person → Prop} {s : Person} (hc : case s) (hb : begun s = false) (hd : s.detained = false)
    (hr : s.restrictedByCourt = false) (hg : ¬ ground s) : Collide (order src case ground) (notBefore True True) s :=
  ⟨Norm.applies_of_no_exceptions rfl hc,
    ⟨⟨trivial, trivial, hb⟩, fun e he => by
      cases List.mem_singleton.1 he
      exact fun hx => hx.elim (fun h => Bool.false_ne_true (hd.symm.trans h)) (fun h => Bool.false_ne_true (hr.symm.trans h))⟩,
    fun _ ⟨h1, h2⟩ => h1.elim h2 fun h => hg h.2⟩

/-- An indictment for a grave bodily injury (Krivični zakon FBiH čl. 172 st. 1, 'od šest mjeseci do pet godina'), an offence against life and body, is confirmed. No detention, court ban or judgment; no other
ground. -/
def injury (p : Post) : Person :=
  { post := p, investigationOrdered := true, investigationClosed := true, indictmentFiled := true, indictmentConfirmed := true, started := true, convicted := false,
    listedOffence := true, minPrisonMonths := 6, maxPrisonMonths := 60, caughtInAct := false, suspected := true, detained := false, restrictedByCourt := false, otherGround := false }

/-- The same for forging a document (Krivični zakon FBiH čl. 373 st. 1, 'novčanom kaznom ili kaznom zatvora do tri godine'), an offence against public order and legal transactions. -/
def forgery (p : Post) : Person := { injury p with minPrisonMonths := 0, maxPrisonMonths := 36 }

/-! ### Controls that hold for every cantonal duty -/

/-- The reading not taken: the measure is one of the employer and no consequence in the sense of čl. 19. -/
theorem no_conflict_if_employer_measure (n : Norm Person Decision) (l : Prop) : ¬ GenuineConflict n (notBefore False l) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- The reading not taken: the measure limits no right. -/
theorem no_conflict_if_no_right_limited (n : Norm Person Decision) (r : Prop) : ¬ GenuineConflict n (notBefore r False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.2.1

/-- Where another ground is given, the measure taken on it honours both. -/
theorem no_collision_with_other_ground (src : Source) (case ground : Person → Prop) (s : Person) (h : ground s) :
    ¬ Collide (order src case ground) (notBefore True True) s :=
  fun ⟨_, _, hc⟩ => hc .onOtherGround ⟨Or.inr ⟨rfl, h⟩, fun e => Decision.noConfusion e⟩

/-- Offences punishable by more than five years: once the indictment is confirmed the two laws agree. -/
theorem no_collision_heavier_confirmed (n : Norm Person Decision) (s : Person) (hy : 60 < s.maxPrisonMonths) (hi : s.indictmentConfirmed = true) :
    ¬ Collide n (notBefore True True) s := by
  intro ⟨_, hb, _⟩
  have h := hb.1.2.2
  simp [begun, Nat.not_le.2 hy, hi] at h

/-- A person in detention: čl. 19 leaves the matter to the rules on detention. -/
theorem no_collision_in_detention (n : Norm Person Decision) (s : Person) (h : s.detained = true) : ¬ Collide n (notBefore True True) s :=
  fun ⟨_, hb, _⟩ => hb.2 otherwiseInZkp (List.mem_singleton.2 rfl) (Or.inl h)

/-! ## BIH-2674 -/

def primary (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 19/23, 20/24, 5/26", article }

def preschool (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article }

def secondary (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article }

/-- Čl. 122 st. 5, čl. 135 st. 5, čl. 71 st. 2 (quoted above). Conditions: a person of st. 1 (every `Person`: holders of leading positions and all staff); the indictment is confirmed; prison of
three months or more can be imposed for the offence. -/
def Staff (s : Person) : Prop := s.indictmentConfirmed = true ∧ 3 ≤ s.maxPrisonMonths

/-- Čl. 147 st. 1, čl. 154 st. 1. Conditions: the head; otherwise as `Staff`. -/
def Head (s : Person) : Prop := s.post = .head ∧ s.indictmentConfirmed = true ∧ 3 ≤ s.maxPrisonMonths

/-- The witness in words: the indictment of a teacher of a primary school in the canton for a grave bodily injury, punishable by six months to five years, is confirmed. There is no detention, no ban by
the court, no judgment and no other ground of suspension. Čl. 122 st. 5 obliges the school to suspend the teacher; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict (order (primary "čl. 122 st. 5") Staff Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The same for the head of a primary school. -/
theorem conflict_head : GenuineConflict (order (primary "čl. 147 st. 1") Head Other) (notBefore True True) :=
  ⟨injury .head, collision ⟨rfl, rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The same in a preschool institution. -/
theorem conflict_preschool : GenuineConflict (order (preschool "čl. 71 st. 2") Staff Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The same for a teacher of a secondary school. -/
theorem conflict_secondary : GenuineConflict (order (secondary "čl. 135 st. 5") Staff Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The same for the head of a secondary school. -/
theorem conflict_secondary_head : GenuineConflict (order (secondary "čl. 154 st. 1") Head Other) (notBefore True True) :=
  ⟨injury .head, collision ⟨rfl, rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

/-- The other reading of the threshold, that the lowest prescribed punishment is three months or more: the conflict stays. -/
theorem conflict_if_lowest_punishment :
    GenuineConflict (order (primary "čl. 122 st. 5") (fun s => s.indictmentConfirmed = true ∧ 3 ≤ s.minPrisonMonths) Other) (notBefore True True) :=
  ⟨injury .worker, collision ⟨rfl, by decide⟩ rfl rfl rfl Bool.false_ne_true, unsettled rfl _ _ True True⟩

end BihLaw.Findings.Bih2674
