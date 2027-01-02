import BihLaw.Defeasible

/-!
# BIH-4187: every right after juvenile prison, limited only by security measures (RS juvenile justice law čl. 60) vs twenty years away from places where children gather and with every journey reported (RS law on the register of sexual offenders against children čl. 14, 15, 16 st. 3)

Formalized in MH-3672. The result rests on readings no clause decides.

**The juvenile law** ("J", Službeni glasnik Republike Srpske 13/10, 61/13, 68/20), čl. 60: 'Послије издржане, опроштене или застарјеле казне малољетничког затвора, малољетници уживају сва права утврђена уставом, законом и другим прописима, осим ако та права
нису ограничена извршењем мјера безбједности из члана 61. т. од а) до ђ) овог закона.' It reaches whoever was a juvenile at the time of the offence, also once of age (čl. 2 st. 3, čl. 10 st. 2).

**The register law** ("R", Službeni glasnik Republike Srpske 28/23):
* čl. 15: 'počiniocima krivičnih djela iz čl. 3, 4. i 5. ovog zakona utvrđuje se obaveza da se uzdržavaju od posjećivanja mjesta na kojima se okupljaju djeca i objekata u kojima se okupljaju djeca'.
* čl. 14: the person 'obavezno je da obavijesti … o svakom putovanju van mjesta prebivališta, odnosno boravišta, … najkasnije 24 časa prije putovanja'.
* čl. 16 st. 3: these duties end 'nakon proteka 20 godina od dana izdržane kazne, ukoliko lice u tom periodu ne izvrši neko od krivičnih djela iz čl. 3, 4. i 5.'

These duties follow from the conviction alone. They are no security measure: J čl. 61 lists those, and a court imposes them (čl. 62).

**The right.** Freedom of movement on the territory of the Republic (Ustav Republike Srpske čl. 21 st. 1); the witness goes to a public playground, open to everybody. Čl. 60 is read as giving the right back against everything that follows from the conviction
but the listed measures: 'осим ако' names the only limits. It can also be read as giving the rights as the laws in force shape them, R among them; then nothing collides (`no_collision_if_rights_as_laws_shape_them`). Against that reading: čl. 60
would then give nothing, since any law could take the right away for the conviction itself.

**Does the Register reach juveniles?** For it: R čl. 3 to 5 name persons finally convicted, without an age; J čl. 57 and 59 call the sentence an 'осуда' held in the criminal record. Against it: R čl. 6, 8 and 16 speak of serving a 'kazna zatvora',
where Krivični zakonik čl. 89 st. 4 names 'zatvora ili maloljetničkog zatvora' apart. `no_collision_if_adults_only` is that reading.

**Priority.** J čl. 11 (as written by 68/20, since it names gazettes of 2017 and 2018): the Krivični zakonik, two other laws 'и други прописи примјењују се ако овим законом није другачије прописано'. J is in force since 1 January 2011 (čl. 201), R since
31 March 2023 (čl. 19), and R has no clause against other laws. The clause and the later date point opposite ways. `settled_if_clause_not_prospective` is the reading on which čl. 11 does not bind a later legislator.
-/

namespace BihLaw.Findings.Bih4187

open BihLaw

/-- A convicted person, and a place or a journey they want to make. -/
structure Outing where
  /-- the sentence was juvenile prison, now served, pardoned or lapsed; otherwise a sentence of an adult, served -/
  juvenilePrison : Bool
  /-- an offence of R čl. 3, 4 or 5 -/
  registerOffence : Bool
  yearsSinceSentence : Nat
  /-- another such offence within the twenty years -/
  offendedAgain : Bool
  /-- a security measure of J čl. 61 a to đ that limits this very right -/
  limitedByMeasure : Bool
  /-- to a place where children gather (R čl. 15) -/
  childrenGather : Bool
  /-- the place, or the way, is open to everybody -/
  openToAll : Bool
  /-- away from the place of residence (R čl. 14) -/
  journey : Bool
  /-- hours between the earliest possible notice and the departure the person needs -/
  noticeHours : Nat
  deriving Repr

/-- Whether the person goes. -/
abbrev Goes := Bool

/-- Whom the Register reaches. -/
inductive Reach where
  | everyone
  | adultsOnly
  deriving Repr, DecidableEq

def juvenileSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    gazette := "Službeni glasnik Republike Srpske 13/10, 61/13, 68/20", article }

def registerSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
    gazette := "Službeni glasnik Republike Srpske 28/23", article }

/-- J čl. 60 (quoted above). Conditions: juvenile prison behind the person; a place open to everybody. Exception: a security measure of čl. 61 a to đ. Allowed: to go. `overrides`: čl. 11, read as holding against every other regulation. -/
def everyRight : Norm Outing Goes :=
  { source := juvenileSource "čl. 60"
    enacted := 20110101
    scope := fun s => s.juvenilePrison = true ∧ s.openToAll = true
    exceptions := [{ source := juvenileSource "čl. 60, čl. 61", holds := fun s => s.limitedByMeasure = true }]
    overrides := fun src => src.act ≠ "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"
    deontic := .permission fun _ c => c = true }

/-- R čl. 16 st. 3 (quoted above). -/
def twentyYears : Exception Outing :=
  { source := registerSource "čl. 16 st. 3", holds := fun s => 20 ≤ s.yearsSinceSentence ∧ s.offendedAgain = false }

/-- R čl. 15 (quoted above). Conditions: an offence of čl. 3 to 5 (on `.adultsOnly`, no juvenile prison), a place where children gather. Exception: čl. 16 st. 3. Compliant: not to go. -/
def stayAway (r : Reach) : Norm Outing Goes :=
  { source := registerSource "čl. 15"
    enacted := 20230331
    scope := fun s => s.registerOffence = true ∧ (r = .adultsOnly → s.juvenilePrison = false) ∧ s.childrenGather = true
    exceptions := [twentyYears]
    deontic := .duty fun _ c => c = false }

/-- R čl. 14 (quoted above). Conditions: as for čl. 15, and a journey. Compliant: to set off only if notice could be given 24 hours before. -/
def reportFirst (r : Reach) : Norm Outing Goes :=
  { source := registerSource "čl. 14"
    enacted := 20230331
    scope := fun s => s.registerOffence = true ∧ (r = .adultsOnly → s.juvenilePrison = false) ∧ s.journey = true
    exceptions := [twentyYears]
    deontic := .duty fun s c => c = true → 24 ≤ s.noticeHours }

/-- Three years after juvenile prison, no measure, a public playground. -/
def witness : Outing := ⟨true, true, 3, false, false, true, true, false, 0⟩

/-- Three years after juvenile prison, a journey that is needed in three hours. -/
def urgent : Outing := ⟨true, true, 3, false, false, false, true, true, 3⟩

theorem everyRight_applies (s : Outing) (h : everyRight.scope s) (hm : s.limitedByMeasure = false) : everyRight.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [everyRight, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun h => Bool.noConfusion (hm.symm.trans h)

theorem within_twenty_years (s : Outing) (h : s.yearsSinceSentence < 20) : ∀ e ∈ [twentyYears], ¬ e.holds s := by
  intro e he
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hd => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h hd.1)

/-- J čl. 11 points to the juvenile law. -/
theorem clause_for_juvenile_law : PrevailsBy .express everyRight (stayAway .everyone) ∧ PrevailsBy .express everyRight (reportFirst .everyone) :=
  ⟨Or.inr ⟨fun h => absurd h (by decide), rfl, rfl⟩, Or.inr ⟨fun h => absurd h (by decide), rfl, rfl⟩⟩

/-- *Lex posterior* points to the register law. -/
theorem later_register_law : PrevailsBy .posterior (stayAway .everyone) everyRight ∧ PrevailsBy .posterior (reportFirst .everyone) everyRight :=
  ⟨⟨rfl, rfl, by decide, by decide, by decide⟩, ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- The witness in words: a person committed the offence of Krivični zakonik čl. 172 st. 3 at 17, served juvenile prison and was released three years ago; no security measure was imposed. They want to take a younger brother to the public playground. J čl. 60
gives them every right back, with security measures as the only limit; R čl. 15 forbids the visit for twenty years. -/
theorem conflict : GenuineConflict everyRight (stayAway .everyone) :=
  ⟨witness, ⟨everyRight_applies _ ⟨rfl, rfl⟩ rfl, ⟨⟨rfl, fun h => Reach.noConfusion h, rfl⟩, within_twenty_years _ (by decide)⟩,
      true, rfl, fun hc => Bool.noConfusion hc⟩,
    fun h => h.2 .posterior later_register_law.1, fun h => h.2 .express clause_for_juvenile_law.1⟩

/-- The same for an urgent journey, which cannot be reported a day before. -/
theorem conflict_journey : GenuineConflict everyRight (reportFirst .everyone) :=
  ⟨urgent, ⟨everyRight_applies _ ⟨rfl, rfl⟩ rfl, ⟨⟨rfl, fun h => Reach.noConfusion h, rfl⟩, within_twenty_years _ (by decide)⟩,
      true, rfl, fun hc => absurd (hc rfl) (by decide)⟩,
    fun h => h.2 .posterior later_register_law.2, fun h => h.2 .express clause_for_juvenile_law.2⟩

/-! ## Controls -/

/-- The juvenile law's rule is not the special one: it also covers other offences. -/
theorem everyRight_not_special : ¬ MoreSpecific everyRight (stayAway .everyone) :=
  fun h => Bool.noConfusion (h.1 { witness with registerOffence := false } ⟨rfl, rfl⟩).1

/-- If the register law reaches only persons sentenced as adults, nothing collides. -/
theorem no_collision_if_adults_only (s : Outing) : ¬ Collide everyRight (stayAway .adultsOnly) s ∧ ¬ Collide everyRight (reportFirst .adultsOnly) s :=
  ⟨fun h => Bool.noConfusion (h.1.1.1.symm.trans (h.2.1.1.2.1 rfl)), fun h => Bool.noConfusion (h.1.1.1.symm.trans (h.2.1.1.2.1 rfl))⟩

/-- The other reading of čl. 60: the rights as the laws in force shape them, so the ban of R is a limit of the right itself. -/
def rightsAsShaped : Norm Outing Goes :=
  { everyRight with exceptions := [{ source := registerSource "čl. 15", holds := (stayAway .everyone).scope }] }

theorem no_collision_if_rights_as_laws_shape_them (s : Outing) : ¬ Collide rightsAsShaped (stayAway .everyone) s :=
  fun hc => not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, hc.2.1.1⟩ hc

/-- After twenty years without a new offence nothing collides. -/
theorem no_collision_after_twenty_years (r : Reach) (s : Outing) (h : twentyYears.holds s) : ¬ Collide everyRight (stayAway r) s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The other reading of čl. 11: it orders the laws it found in force and does not bind a later legislator. -/
def everyRightNoClause : Norm Outing Goes := { everyRight with overrides := fun _ => False }

/-- Then the later register law prevails and the pair is no defect. -/
theorem settled_if_clause_not_prospective : Settled (stayAway .everyone) everyRightNoClause := by
  refine ⟨⟨.posterior, rfl, later_register_law.1⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact everyRight_not_special hp.2.2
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

end BihLaw.Findings.Bih4187
