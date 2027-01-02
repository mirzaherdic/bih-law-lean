import BihLaw.Defeasible

/-!
# BIH-4190, second formalization (MH-3940)

Written from the claim and the articles alone: the RS law on the register of persons convicted of sexual offences against
children (28/23), Protocol 4 to the European Convention (the Court's Bosnian translation) and the Constitution of RS.

For twenty years after the sentence the law orders everyone convicted of such an offence to keep away from all places where
children gather (čl. 15) and to report every journey out of the place of residence a day before (čl. 14). A breach is a
misdemeanour (čl. 17 st. 3). No body looks at the person, the offence or the reason for the visit or journey. Protocol 4 and the
Constitution give everyone freedom of movement and admit only limits that are necessary. Necessity is an open term.
-/

namespace BihLaw.Findings.Bih4190CrossCheck

/-- The offence of the conviction, as čl. 3, 4 and 5 divide them. -/
inductive Offence where
  /-- trafficking in children (čl. 3 st. 1 tač. 1) -/
  | childTrafficking
  /-- a sexual offence against a child or minor (čl. 3 st. 1 tač. 2 to 11, st. 2; čl. 4; čl. 5) -/
  | sexualAgainstChild
  | other
  deriving Repr, DecidableEq

/-- A person in RS is about to go to a place where children gather, or out of their place of residence. -/
structure Situation where
  offence : Offence
  /-- "pravosnažno osuđeno" -/
  finalConviction : Bool
  /-- in the criminal record kept in RS (čl. 3, 4) -/
  inRsCriminalRecord : Bool
  /-- with registered residence or stay in RS (čl. 5) -/
  residesInRs : Bool
  /-- full years since the day the sentence was served ("od dana izdržane kazne"); `none` while it is not -/
  yearsSinceSentence : Option Nat
  /-- an offence of čl. 3, 4 or 5 committed in those twenty years (čl. 16 st. 3) -/
  repeated : Bool
  /-- "zakonito nalazi na teritoriji" (Protocol 4 čl. 2 st. 1) -/
  lawfullyPresent : Bool
  /-- a prison sentence or custody keeps the person from moving at all -/
  detained : Bool
  /-- derogation in war or another public emergency (Convention čl. 15, with Protocol 4 čl. 6) -/
  derogation : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- goes to a place or building where children gather: a school yard, a playground, a children's event (čl. 15) -/
  visitsChildrensPlace : Bool
  /-- travels out of the place of residence (čl. 14) -/
  travels : Bool
  /-- the police unit was told of the journey, destination and length at least 24 hours before (čl. 14) -/
  reportedDayBefore : Bool
  deriving Repr, DecidableEq

def registerLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
    gazette := "Službeni glasnik Republike Srpske 28/23", article }

def protocol (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Protokol broj 4 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda, kojim se osiguravaju određena prava i \
slobode koje nisu uključene u Konvenciju i Prvi protokol uz nju"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article }

def rsConstitution (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, \
26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05, 48/11"
    article }

/-- The persons with the duties of čl. 14 and 15: "za krivično djelo iz čl. 3, 4. i 5. ovog zakona". -/
def Registered (s : Situation) : Prop :=
  s.finalConviction = true ∧
    ((s.inRsCriminalRecord = true ∧ s.offence ≠ .other) ∨ (s.residesInRs = true ∧ s.offence = .sexualAgainstChild))

/-- Is the ban on places where children gather necessary for this person and visit? -/
def banNecessary : OpenTerm Situation :=
  { term := "nužna u demokratskom društvu"
    source := protocol "čl. 2 st. 3"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the text lists the aims, the prevention of crime and the protection of others among them, and leaves the weighing of \
the ban against them to the court" }

/-- Is the duty to report each journey a day before necessary for this person and journey? -/
def reportNecessary : OpenTerm Situation :=
  { banNecessary with why := "as for the ban, of the duty to report each journey a day before" }

/-- Is the ban necessary in the words of the Constitution of RS? -/
def banNecessaryRs : OpenTerm Situation :=
  { term := "neophodno radi vođenja krivičnog postupka ili radi zaštite bezbjednosti i zdravlja ljudi"
    source := rsConstitution "čl. 21 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of Republika Srpska"
    why := "the text names the aims and gives no measure of what is necessary for them" }

/-- Is the duty to report necessary in the words of the Constitution of RS? -/
def reportNecessaryRs : OpenTerm Situation :=
  { banNecessaryRs with why := "as for the ban, of the duty to report each journey a day before" }

/-- Čl. 16 st. 3: "Obaveze iz čl. 13, 14. i 15. ovog zakona prestaju nakon proteka 20 godina od dana izdržane kazne, ukoliko lice u
tom periodu ne izvrši neko od krivičnih djela iz čl. 3, 4. i 5. ovog zakona." -/
def twentyYears : Exception Situation :=
  { source := registerLaw "čl. 16 st. 3"
    holds := fun s => s.repeated = false ∧ ∃ n, s.yearsSinceSentence = some n ∧ 20 ≤ n }

/-- Čl. 15: "… počiniocima krivičnih djela iz čl. 3, 4. i 5. ovog zakona utvrđuje se obaveza da se uzdržavaju od posjećivanja mjesta na
kojima se okupljaju djeca i objekata u kojima se okupljaju djeca, kao što su školske zgrade, školska dvorišta, vrtići, igrališta,
igraonice, dječje manifestacije i slično." No exception for a parent or for a visit with leave, and no decision of a court.
Čl. 17 st. 3 fines or imprisons whoever does not carry the duty out, so it is an order, not advice. -/
def placeBan : Norm Situation Conduct :=
  { source := registerLaw "čl. 15; čl. 16 st. 3"
    scope := Registered
    exceptions := [twentyYears]
    deontic := .duty fun _ c => c.visitsChildrensPlace = false }

/-- Čl. 14: "… obavezno je da obavijesti nadležnu organizacionu jedinicu Ministarstva unutrašnjih poslova … o svakom putovanju van
mjesta prebivališta, odnosno boravišta, odredištu i dužini trajanja putovanja najkasnije 24 časa prije putovanja". So a journey
decided on today may not begin today. -/
def reportJourneys : Norm Situation Conduct :=
  { source := registerLaw "čl. 14; čl. 16 st. 3"
    scope := Registered
    exceptions := [twentyYears]
    deontic := .duty fun _ c => c.travels = true → c.reportedDayBefore = true }

/-- Protocol 4 čl. 2 st. 1: "Svako ko se zakonito nalazi na teritoriji jedne države ima, na toj teritoriji, pravo na slobodu kretanja i
slobodu izbora boravišta." St. 3: "Nikakva ograničenja ne mogu se postaviti … osim onih koja su u skladu sa zakonom i koja su
nužna u demokratskom društvu …". That the limits are laid down by a law is granted. A person in prison has lost the freedom under
Convention čl. 5. St. 4 (limits "u posebnim oblastima", in the public interest) is read as limits for a defined area and whoever is
in it; the duties here follow a class of persons everywhere in RS, so it does not reach them. An inference, tested in
`no_conflict_if_area_limit`. Whoever may go where they like may do so unreported. Ustav BiH čl. II st. 2: `outranks`. -/
def movement (necessary : OpenTerm Situation) : Norm Situation Conduct :=
  { source := protocol "čl. 2 st. 1, 3"
    scope := fun s => s.lawfullyPresent = true
    exceptions :=
      [ ⟨protocol "čl. 2 st. 3", necessary.Holds⟩,
        ⟨protocol "čl. 2 st. 3", fun s => s.detained = true⟩,
        ⟨protocol "čl. 6", fun s => s.derogation = true⟩ ]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .permission fun _ _ => True }

/-- Ustav RS čl. 21 st. 1: "Građani se mogu slobodno kretati, nastanjivati i boraviti na teritoriji Republike …". St. 2: "Zakonom se
mogu uvesti ograničenja kretanja samo ako je to neophodno radi vođenja krivičnog postupka ili radi zaštite bezbjednosti i zdravlja
ljudi." Čl. 49 st. 4: čl. 21 is for everyone ("odnose se na sve, a ne samo na građane"). -/
def movementRs (necessary : OpenTerm Situation) : Norm Situation Conduct :=
  { source := rsConstitution "čl. 21 st. 1, 2; čl. 49 st. 4"
    scope := fun _ => True
    exceptions :=
      [ ⟨rsConstitution "čl. 21 st. 2", necessary.Holds⟩,
        ⟨rsConstitution "čl. 21 st. 2", fun s => s.detained = true⟩ ]
    deontic := .permission fun _ _ => True }

/-- Nineteen years ago the person served a short sentence for an offence of čl. 3; nothing has happened since, and nobody has found
any danger. They want to fetch their own child from school, and, called in the morning to a sick parent in another town, to leave at
once. -/
def witness : Situation :=
  { offence := .sexualAgainstChild, finalConviction := true, inRsCriminalRecord := true, residesInRs := true
    yearsSinceSentence := some 19, repeated := false, lawfullyPresent := true, detained := false, derogation := false }

theorem not_twentyYears : ¬ twentyYears.holds witness := by
  intro ⟨_, n, hn, h⟩
  cases hn
  exact absurd h (by decide)

theorem law_applies (d : Deontic Situation Conduct) (src : Source) :
    Norm.applies { source := src, scope := Registered, exceptions := [twentyYears], deontic := d } witness := by
  refine ⟨⟨rfl, Or.inl ⟨rfl, by decide⟩⟩, ?_⟩
  intro e he
  simp only [List.mem_singleton] at he
  subst he
  exact not_twentyYears

theorem movement_applies {t : OpenTerm Situation} (h : ¬ t.Holds witness) : (movement t).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [movement, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact h
  · intro hd; cases hd
  · intro hd; cases hd

theorem movementRs_applies {t : OpenTerm Situation} (h : ¬ t.Holds witness) : (movementRs t).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [movementRs, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · intro hd; cases hd

/-- **BIH-4190.** If the ban is not necessary in a democratic society for the person of the witness situation, Protocol 4 lets
them go to the school and čl. 15 forbids it. -/
theorem conflict (h : ¬ banNecessary.Holds witness) : GenuineConflict (movement banNecessary) placeBan :=
  ⟨witness, ⟨movement_applies h, law_applies _ _, ⟨true, false, false⟩, trivial, by intro h; cases h⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- The same for the journey: Protocol 4 lets the person leave today, čl. 14 asks for a report a day before. -/
theorem conflict_report (h : ¬ reportNecessary.Holds witness) : GenuineConflict (movement reportNecessary) reportJourneys :=
  ⟨witness, ⟨movement_applies h, law_applies _ _, ⟨false, true, false⟩, trivial, by intro h; cases h rfl⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- The ban against the Constitution of RS, whose rank does not settle the pair (čl. 108 st. 1). -/
theorem conflict_rs (h : ¬ banNecessaryRs.Holds witness) : GenuineConflict (movementRs banNecessaryRs) placeBan :=
  ⟨witness, ⟨movementRs_applies h, law_applies _ _, ⟨true, false, false⟩, trivial, by intro h; cases h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The duty to report against the Constitution of RS. -/
theorem conflict_report_rs (h : ¬ reportNecessaryRs.Holds witness) :
    GenuineConflict (movementRs reportNecessaryRs) reportJourneys :=
  ⟨witness, ⟨movementRs_applies h, law_applies _ _, ⟨false, true, false⟩, trivial, by intro h; cases h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: where the limit is necessary, the freedom gives way. -/
theorem no_conflict_if_necessary (t : OpenTerm Situation) (d : Norm Situation Conduct) (s : Situation) (h : t.Holds s) :
    ¬ GenuineConflictAt (movement t) d s ∧ ¬ GenuineConflictAt (movementRs t) d s :=
  ⟨not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩), not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)⟩

/-- Control: twenty years after the sentence, without another such offence, the duties have ended. -/
theorem no_conflict_after_twenty_years (t : OpenTerm Situation) (s : Situation) (h : twentyYears.holds s) :
    ¬ GenuineConflictAt (movement t) placeBan s ∧ ¬ GenuineConflictAt (movement t) reportJourneys s :=
  ⟨not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩), not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)⟩

/-- Control, the reading not taken of Protocol 4 čl. 2 st. 4: if the places where children gather were a "posebna oblast" and the ban
justified by the public interest there, the freedom would give way for them under the Protocol. The Constitution of RS has no such
paragraph. -/
def movementOutsideAreas (t : OpenTerm Situation) : Norm Situation Conduct :=
  { movement t with deontic := .permission fun _ c => c.visitsChildrensPlace = false }

theorem no_conflict_if_area_limit (t : OpenTerm Situation) : ¬ GenuineConflict (movementOutsideAreas t) placeBan :=
  fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha

/-- Control: if a duty to report were no limit on movement, only the journey itself would be free, and a reported one honours
both. -/
def movementReported (t : OpenTerm Situation) : Norm Situation Conduct :=
  { movement t with deontic := .permission fun _ c => c.travels = true → c.reportedDayBefore = true }

theorem no_conflict_if_report_no_limit (t : OpenTerm Situation) : ¬ GenuineConflict (movementReported t) reportJourneys :=
  fun ⟨_, ⟨_, _, _, ha, hn⟩, _⟩ => hn ha

end BihLaw.Findings.Bih4190CrossCheck
