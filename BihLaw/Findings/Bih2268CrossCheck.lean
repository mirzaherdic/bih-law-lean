import BihLaw.Defeasible

/-!
# BIH-2268, blind cross-check (MH-1972)

Independent second formalization, from the claim and the corpus text only. A court imposed the measure of obligatory treatment of addiction
beside a sentence of imprisonment; the sentence ends and the treatment is not finished. ZIKS čl. 228 st. 1 (with čl. 183 st. 2) fines the
released person who does not go on with 'obaveznim liječenjem'. Under KZ čl. 75 st. 2 with čl. 74 st. 3 the measure lasts 'najduže do isteka
izdržavanja kazne zatvora', so nothing obliges that person to be treated any more.

The two laws speak of one measure under two names: 'obavezno liječenje narkomana i alkoholičara' (ZIKS, 1998) and 'obavezno liječenje od
ovisnosti', 'od alkohola ili opojnih droga' (KZ čl. 71 b, 75 st. 1, 2003). KZ čl. 420 st. 1 has the names of earlier measures brought into line.
-/

namespace BihLaw.Findings.Bih2268CrossCheck

/-- The Zakon o izvršenju krivičnih sankcija FBiH, at the article given. -/
def ziks (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 44/98, 42/99 (ispr.), 12/09, 42/11, 39/24"
    article }

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The sanction the measure stands beside (KZ čl. 74 st. 2, čl. 75 st. 2). -/
inductive Sanction where
  /-- 'kazna zatvora', served; also after a suspended sentence was revoked (ZIKS čl. 183 st. 4) -/
  | prison
  /-- 'rad za opće dobro na slobodi' -/
  | communityWork
  /-- 'uvjetna osuda' -/
  | suspended
  deriving DecidableEq

inductive Stage where
  /-- the sentence, the work or the time of supervision still runs -/
  | running
  /-- released from prison on conditional release, before the sentence expires (KZ čl. 75 st. 4: treatment may go on) -/
  | conditionalRelease
  /-- 'isteka izdržavanja kazne zatvora ili izvršenja rada … ili isteka vremena provjeravanja'; a prisoner is then released -/
  | expired
  deriving DecidableEq

/-- A person on whom a court finally imposed the measure of obligatory treatment of addiction. -/
structure Situation where
  sanction : Sanction
  stage : Stage
  /-- 'dovršeno obavezno liječenje' -/
  treatmentFinished : Bool
  /-- 'prestanu razlozi zbog kojih je izrečena' -/
  reasonsCeased : Bool

inductive Conduct where
  | continues
  | stops
  deriving DecidableEq

/-- Whether the treatment is still needed is for the prison to assess. -/
def needed : OpenTerm Situation :=
  { term := "koje je po ocjeni ustanove potrebno"
    source := ziks "čl. 228 st. 1"
    decidedBy := "the prison (or other institution) that releases the person"
    why := "the law leaves the need for further treatment to the institution's assessment and gives no criteria" }

/-- ZIKS čl. 228 st. 1, last limb: 'Novčanom kaznom u iznosu od 50 do 200 KM kaznit će se za prekršaj … osuđena osoba koja po otpuštanju iz
određene ustanove za izvršenje kazne zatvora ne nastavi sa obaveznim liječenjem, koje je po ocjeni ustanove potrebno (stav 2. člana 183. …)'.
Čl. 183 st. 2: 'Ako do isteka kazne zatvora nije dovršeno obavezno liječenje osuđene osobe iz stava 1. ovog člana, ustanova … obavijestit će
o tome sud …, kako bi se organizovao njen prihvat radi nastavka liječenja na slobodi.' The limb names čl. 183 st. 2, so it is about release
at the end of the sentence with the treatment unfinished. A fine for not going on is a duty to go on.
In force on the eighth day after 23. 11. 1998 (čl. 239); no amendment touched either article. -/
def mustContinue : Norm Situation Conduct where
  source := ziks "čl. 228 st. 1, čl. 183 st. 2, čl. 183 st. 1"
  enacted := 19981201
  scope s := s.sanction = .prison ∧ s.stage = .expired ∧ s.treatmentFinished = false ∧ needed.Holds s
  deontic := .duty fun _ c => c = .continues

/-- KZ čl. 75 st. 2: the measure 'se … može izreći uz istu krivičnopravnu sankciju, u istom trajanju i na isti način kako je ovim zakonom
propisano za sigurnosnu mjeru obaveznog psihijatrijskog liječenja'. Čl. 74 st. 3: it 'traje dok ne prestanu razlozi zbog kojih je izrečena,
ali najduže do isteka izdržavanja kazne zatvora ili izvršenja rada za opće dobro na slobodi ili isteka vremena provjeravanja uz uvjetnu
osudu'. Once the measure has ended the person may go on with treatment or stop. In force on 1. 8. 2003 (čl. 421); 42/10 left both paragraphs. -/
def measureOver : Norm Situation Conduct where
  source := kz "čl. 75 st. 2, čl. 74 st. 3"
  enacted := 20030801
  scope s := s.reasonsCeased = true ∨ s.stage = .expired
  deontic := .permission fun _ _ => True

/-- A prisoner treated for heroin addiction serves the sentence to its last day; the treatment is not finished. -/
def released : Situation := { sanction := .prison, stage := .expired, treatmentFinished := false, reasonsCeased := false }

/-- Only the KZ: the time of supervision of a suspended sentence has run out. -/
def supervisionOver : Situation := { released with sanction := .suspended }

/-- The ZIKS norm is strictly narrower. -/
theorem special : PrevailsBy .specialis mustContinue measureOver :=
  ⟨rfl, rfl, fun _ h => Or.inr h.2.1, supervisionOver, Or.inr rfl, by simp [mustContinue, supervisionOver, released]⟩

/-- The KZ is later. -/
theorem later : PrevailsBy .posterior measureOver mustContinue := by
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩ <;> simp [measureOver, mustContinue, kz, ziks]

/-- The sentence has expired, so the measure has ended (KZ) and the person may stop the treatment. The treatment is unfinished and, if the prison
assesses that it is still needed, ZIKS fines the person for stopping. The special law is the earlier one, the general law the later one, and
neither has a clause on the other. -/
theorem conflict (h : Determined [needed] released) : GenuineConflict mustContinue measureOver :=
  ⟨released,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, h _ (List.mem_singleton.2 rfl)⟩,
      Norm.applies_of_no_exceptions rfl (Or.inr rfl), .stops, trivial, by simp⟩,
    unsettled_specialis_posterior special later⟩

/-! ## Controls -/

/-- Before the sentence expires nothing collides, on conditional release too. -/
theorem no_collision_before_expiry (s : Situation) (h : s.stage ≠ .expired) : ¬ Collide mustContinue measureOver s :=
  fun hc => h hc.1.1.2.1

/-- The reading not taken: the last limb of čl. 228 st. 1 also reaches conditional release ('po otpuštanju'), and is compared whole. -/
def mustContinueWide : Norm Situation Conduct :=
  { mustContinue with
    scope := fun s => s.sanction = .prison ∧ (s.stage = .expired ∨ s.stage = .conditionalRelease) ∧ s.treatmentFinished = false ∧
      needed.Holds s }

/-- Then the conditions cross and the later KZ prevails. The reference to čl. 183 st. 2 ('do isteka kazne zatvora') speaks against it. -/
theorem settled_if_conditional_release_too
    (h : needed.Holds { released with stage := .conditionalRelease }) : Settled measureOver mustContinueWide := by
  refine ⟨⟨.posterior, rfl, later⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    have := hp.2.2.1 { released with stage := .conditionalRelease } ⟨rfl, Or.inr rfl, rfl, h⟩
    simp [measureOver, released] at this
  | posterior => exact absurd hp.2.2.2.2 (by simp [measureOver, mustContinueWide, mustContinue])
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases h
    · exact h
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih2268CrossCheck
