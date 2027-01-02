import BihLaw.Defeasible

/-!
# BIH-4190: for twenty years no convicted person may go where children gather, and every journey is reported a day before (RS law on the register čl. 14, 15, 16 st. 3) vs freedom of movement limited only where necessary (Protocol 4 čl. 2, Ustav Republike Srpske čl. 21)

Formalized in MH-3673. The result rests on open terms.

**The register law** ("R", Službeni glasnik Republike Srpske 28/23):
* čl. 15: 'počiniocima krivičnih djela iz čl. 3, 4. i 5. ovog zakona utvrđuje se obaveza da se uzdržavaju od posjećivanja mjesta na kojima se okupljaju djeca i objekata u kojima se okupljaju djeca, kao što su školske zgrade, školska dvorišta,
  vrtići, igrališta, igraonice, dječje manifestacije i slično.'
* čl. 14: the person 'obavezno je da obavijesti nadležnu organizacionu jedinicu … o svakom putovanju van mjesta prebivališta, odnosno boravišta, … najkasnije 24 časa prije putovanja'.
* čl. 16 st. 3: both duties end 'nakon proteka 20 godina od dana izdržane kazne, ukoliko lice u tom periodu ne izvrši neko od krivičnih djela iz čl. 3, 4. i 5.' (an `Exception`).
* čl. 17 st. 3: a fine of 1.000 to 5.000 KM or 30 to 60 days of prison. So these are bans, no mere conditions of a right.
* No court or authority decides on the duties or may shorten them, and čl. 15 has no exception, for the person's own child either.

**Protocol 4**, čl. 2 st. 1: 'Svako ko se zakonito nalazi na teritoriji jedne države ima, na toj teritoriji, pravo na slobodu kretanja'. St. 3: no limits 'osim onih koja su u skladu sa zakonom i koja su nužna u demokratskom društvu u interesu …'
(listed aims). St. 4: the rights may also be limited 'u posebnim oblastima', if justified by the public interest. That is read as particular areas of the country; čl. 15 names kinds of places everywhere (`no_collision_if_special_area` is the other reading).

**Ustav Republike Srpske**, čl. 21 st. 1 gives the freedom to move on the territory of the Republic (to everyone: čl. 49 st. 4); st. 2: 'Zakonom se mogu uvesti ograničenja kretanja samo ako je to neophodno radi vođenja krivičnog postupka ili radi
zaštite bezbjednosti i zdravlja ljudi.'

**Is čl. 15 about movement?** The European Court's Guide on Article 2 of Protocol No. 4 (31 August 2026) counts bans on going to bars and amusement arcades or attending public meetings, as part of special supervision, among the restrictions of that
freedom (section on its scope, citing De Tommaso v. Italy). The witness goes to a public playground, which is open to everybody, so no owner's consent is at stake.

**The open terms.** Necessity is for the courts. For the conflict: the Guide, §§ 223 to 225, 227, 236, reports breaches in numerous cases of an 'automatic, blanket measure, without any examination or periodic reassessment', and asks for an
individualised assessment. Against it: the aim is weighty, the duties end, and čl. 14 only asks for a notice; in Timofeyev and Postupkin v. Russia (Guide § 242) three years of surveillance without review were accepted, but for a repeat and dangerous
offender placed under it individually. No judgment on a general ban of this kind was found.
-/

namespace BihLaw.Findings.Bih4190

open BihLaw

/-- A place the person wants to go to. -/
structure Visit where
  /-- finally convicted of an offence of R čl. 3, 4 or 5; the sentence has been served -/
  convictedUnderArt3to5 : Bool
  /-- full years since the sentence was served -/
  yearsSinceSentence : Nat
  /-- another offence of čl. 3 to 5 within the twenty years -/
  offendedAgain : Bool
  /-- a place or building where children gather (čl. 15) -/
  childrenGather : Bool
  /-- the place is open to everybody -/
  openToAll : Bool
  /-- lawfully on the territory (Protocol 4 čl. 2 st. 1) -/
  lawfullyPresent : Bool
  /-- within a particular area for which a law limits movement in the public interest (Protocol 4 čl. 2 st. 4) -/
  specialArea : Bool
  deriving Repr

/-- Whether the person goes there. -/
abbrev Goes := Bool

def registerSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
    gazette := "Službeni glasnik Republike Srpske 28/23", article }

def protocolSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Protokol broj 4 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda, kojim se osiguravaju određena prava i slobode koje nisu uključene u Konvenciju i Prvi protokol uz nju"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe, Bosnian translation)", article }

def ustavSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11", article }

/-- `Holds`: the limit is necessary in a democratic society for an aim of Protocol 4 čl. 2 st. 3, in the case at hand. -/
def necessary (S : Type) : OpenTerm S :=
  { term := "nužna u demokratskom društvu", source := protocolSource "čl. 2 st. 3"
    decidedBy := "the courts applying the Convention, in the last instance the European Court of Human Rights"
    why := "the Protocol lists the aims but gives no measure of necessity" }

/-- `Holds`: the limit is indispensable for criminal proceedings or for the safety and health of people (Ustav RS čl. 21 st. 2), in the case at hand. -/
def indispensable (S : Type) : OpenTerm S :=
  { term := "neophodno radi vođenja krivičnog postupka ili radi zaštite bezbjednosti i zdravlja ljudi", source := ustavSource "čl. 21 st. 2"
    decidedBy := "the courts, in the end the Constitutional Court of Republika Srpska"
    why := "the Constitution names the aims but gives no measure of what they make indispensable" }

/-- R čl. 16 st. 3 (quoted above): twenty years have passed without another such offence. -/
def dutiesEnded (years : Nat) (again : Bool) : Prop := 20 ≤ years ∧ again = false

/-! ## The ban on places where children gather -/

/-- R čl. 15 (quoted above). Conditions: a person convicted under čl. 3 to 5, a place where children gather. Exception: čl. 16 st. 3. Compliant: not to go there. -/
def stayAway : Norm Visit Goes :=
  { source := registerSource "čl. 15"
    scope := fun s => s.convictedUnderArt3to5 = true ∧ s.childrenGather = true
    exceptions := [{ source := registerSource "čl. 16 st. 3", holds := fun s => dutiesEnded s.yearsSinceSentence s.offendedAgain }]
    deontic := .duty fun _ c => c = false }

/-- Protocol 4 čl. 2 st. 1 (quoted above). Conditions: lawfully present; the place is open to everybody. Exceptions: a necessary limit (st. 3), a particular area (st. 4). Priority: Constitution of BiH čl. II st. 2. -/
def freedom : Norm Visit Goes :=
  { source := protocolSource "čl. 2"
    scope := fun s => s.lawfullyPresent = true ∧ s.openToAll = true
    exceptions := [
      { source := protocolSource "čl. 2 st. 3", holds := fun s => (necessary Visit).Holds s },
      { source := protocolSource "čl. 2 st. 4", holds := fun s => s.specialArea = true }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c = true }

/-- Ustav RS čl. 21 st. 1 (quoted above). Exception: an indispensable limit laid down by a law (st. 2). -/
def freedomUstav : Norm Visit Goes :=
  { source := ustavSource "čl. 21"
    scope := fun s => s.lawfullyPresent = true ∧ s.openToAll = true
    exceptions := [{ source := ustavSource "čl. 21 st. 2", holds := fun s => (indispensable Visit).Holds s }]
    deontic := .permission fun _ c => c = true }

/-- Nineteen years after the sentence, no new offence, a public playground. -/
def witness : Visit := ⟨true, 19, false, true, true, true, false⟩

theorem stayAway_applies : stayAway.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stayAway, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact fun hd => absurd hd.1 (by decide)

theorem freedom_applies (h : ¬ (necessary Visit).Holds witness) : freedom.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · exact fun hf => Bool.noConfusion hf

theorem freedomUstav_applies (h : ¬ (indispensable Visit).Holds witness) : freedomUstav.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [freedomUstav, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact h

/-- The witness in words: a person convicted once of showing pornography to a child (Krivični zakonik čl. 177) served the sentence nineteen years ago and has done nothing since. They want to take their own small child to the public playground beside
their building. Čl. 15 forbids it and čl. 17 st. 3 punishes it. If the ban is not necessary in a democratic society in this case, čl. 2 of Protocol 4 lets them go. The two are of different legal orders and neither gives way by its own words. -/
theorem conflict (h : ¬ (necessary Visit).Holds witness) : GenuineConflict stayAway freedom :=
  ⟨witness, ⟨stayAway_applies, freedom_applies h, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩

/-- The same against the Constitution of Republika Srpska, on its own open term. -/
theorem conflict_ustav (h : ¬ (indispensable Visit).Holds witness) : GenuineConflict stayAway freedomUstav :=
  ⟨witness, ⟨stayAway_applies, freedomUstav_applies h, true, rfl, fun hc => Bool.noConfusion hc⟩,
    unsettled_of_rank_ne (fun hr => Rank.noConfusion hr) (fun hy => hy) (fun hy => hy)⟩

/-- Protocol 4 (Constitution of BiH čl. II st. 2) and the Constitution of Republika Srpska (its čl. 108 st. 1) are the norms to apply; that does not cure the law. -/
theorem freedom_superior : PrevailsBy .superior freedom stayAway ∧ PrevailsBy .superior freedomUstav stayAway :=
  ⟨⟨Or.inr (Or.inr fun h => Rank.noConfusion h), fun h => h⟩, ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩⟩

/-! ## The notice of every journey -/

/-- A journey away from the place of residence. -/
structure Journey where
  convictedUnderArt3to5 : Bool
  yearsSinceSentence : Nat
  offendedAgain : Bool
  /-- hours between the earliest moment the person can give notice and the departure they need -/
  noticeHours : Nat
  lawfullyPresent : Bool
  deriving Repr

/-- Whether the person sets off at that time. -/
abbrev SetsOff := Bool

/-- R čl. 14 (quoted above). Exception: čl. 16 st. 3. Compliant: to set off only if notice could be given 24 hours before. -/
def reportFirst : Norm Journey SetsOff :=
  { source := registerSource "čl. 14"
    scope := fun s => s.convictedUnderArt3to5 = true
    exceptions := [{ source := registerSource "čl. 16 st. 3", holds := fun s => dutiesEnded s.yearsSinceSentence s.offendedAgain }]
    deontic := .duty fun s c => c = true → 24 ≤ s.noticeHours }

/-- Protocol 4 čl. 2 st. 1 for the journey. Exception: a necessary limit (st. 3). -/
def freedomToTravel : Norm Journey SetsOff :=
  { source := protocolSource "čl. 2"
    scope := fun s => s.lawfullyPresent = true
    exceptions := [{ source := protocolSource "čl. 2 st. 3", holds := fun s => (necessary Journey).Holds s }]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ c => c = true }

/-- A parent in another town has been taken to hospital; the person can leave in three hours. -/
def urgent : Journey := ⟨true, 19, false, 3, true⟩

/-- The second half of the finding: an urgent journey cannot be reported a day before, and čl. 14 has no exception. -/
theorem conflict_journey (h : ¬ (necessary Journey).Holds urgent) : GenuineConflict reportFirst freedomToTravel := by
  refine ⟨urgent, ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, true, rfl, fun hc => absurd (hc rfl) (by decide)⟩,
    unsettled_of_order_ne (fun hj => Jurisdiction.noConfusion hj) (fun hy => hy) (fun hy => hy)⟩
  · intro e he
    simp only [reportFirst, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun hd => absurd hd.1 (by decide)
  · intro e he
    simp only [freedomToTravel, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact h

/-! ## Controls -/

/-- Where the ban is necessary, nothing collides with Protocol 4. -/
theorem no_collision_if_necessary (s : Visit) (h : (necessary Visit).Holds s) : ¬ Collide stayAway freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Where it is indispensable for people's safety, nothing collides with the Constitution of Republika Srpska. -/
theorem no_collision_if_indispensable (s : Visit) (h : (indispensable Visit).Holds s) : ¬ Collide stayAway freedomUstav s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- The reading not taken: a clear line drawn by a law for this kind of offence is enough by itself. -/
def freedomIfLineSuffices : Norm Visit Goes :=
  { freedom with exceptions := [{ source := protocolSource "čl. 2 st. 3", holds := stayAway.scope }] }

theorem no_collision_if_line_suffices (s : Visit) : ¬ Collide stayAway freedomIfLineSuffices s :=
  fun hc => not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, hc.1.1⟩ hc

/-- If places where children gather were 'posebne oblasti' of st. 4, limited in the public interest, nothing would collide there. -/
theorem no_collision_if_special_area (s : Visit) (h : s.specialArea = true) : ¬ Collide stayAway freedom s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self _ _), h⟩

/-- After twenty years without a new offence nothing collides. -/
theorem no_collision_after_twenty_years (s : Visit) (h : dutiesEnded s.yearsSinceSentence s.offendedAgain) : ¬ Collide stayAway freedom s :=
  not_collide_of_defeated_left ⟨_, List.mem_cons_self _ _, h⟩

/-- A journey that can be reported a day before collides with nothing. -/
theorem no_collision_if_notice_possible (s : Journey) (h : 24 ≤ s.noticeHours) : ¬ Collide reportFirst freedomToTravel s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => h

end BihLaw.Findings.Bih4190
