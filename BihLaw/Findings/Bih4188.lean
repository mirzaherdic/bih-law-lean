import BihLaw.Defects

/-!
# BIH-4188: a person released before the RS law on the register of sexual offenders against children must report within 15 days of the end of the sentence (čl. 13 st. 1)

Formalized in MH-3672. The defect is proved on the letter of čl. 13 st. 1. Two other readings remove it and no words decide between them (`Reading`).

**The law** (Službeni glasnik Republike Srpske 28/23; published 23 March 2023, in force on the eighth day after, čl. 19: 31 March 2023):
* čl. 13 st. 1: 'Lice koje je pravosnažno osuđeno za krivično djelo iz čl. 3, 4. i 5. ovog zakona, dužno je da se u roku od 15 dana od dana izdržane kazne javi nadležnoj organizacionoj jedinici Ministarstva unutrašnjih poslova po mjestu prebivališta,
  odnosno boravišta, te da se svakih šest mjeseci od dana izdržane kazne tom organu lično javlja.'
* čl. 4: entered are also persons convicted 'prema zakonima koji su prestali da važe'. Čl. 5: also persons whose criminal record is kept elsewhere and who have registered residence in Republika Srpska.
* čl. 16 st. 2: 'Ako se upis lica u Registar vrši na osnovu podataka iz kaznene evidencije, lice ovlašteno za vođenje Registra će u roku od mjesec dana nakon upisa u Registar obavijestiti upisano lice o obavezama iz čl. 13, 14. i 15.'
* čl. 16 st. 3: the duties end after twenty years from the end of the sentence without another such offence (an `Exception`).
* čl. 17 st. 3: a fine or prison for whoever 'ne izvrši neku od obaveza navedenih u čl. 13, 14. i 15.'

**What makes the duty impossible**: a report under this law can be made only from the day the law binds the person: its entry into force, or for a person of čl. 5 the later day of registering residence, before which there is no competent unit 'po mjestu
prebivališta, odnosno boravišta'.

**Readings**:
* `.letter`: čl. 13 binds everyone convicted, and the 15 days run from the end of the sentence. For it: the words, and čl. 16 st. 2, which has persons entered from the record told of the duties of čl. 13 whole.
* `.laterReleases`: the first report is owed only where its 15 days had not passed when the law began to bind the person; the others owe only the report every six months. For it: Ustav Republike Srpske
  čl. 110 st. 1, 'Zakoni, drugi propisi i opšti akti ne mogu imati povratno dejstvo', save for single provisions a law itself names in the general interest (st. 2); čl. 13 names no such effect.
* `.fromNotice`: for persons entered from the record the 15 days run from the notice of čl. 16 st. 2. For it: the notice would else tell them of a period long over.

The report every six months can be met and is not part of the finding. Days are counted from 1 January 2015.
-/

namespace BihLaw.Findings.Bih4188

open BihLaw

/-- A person who has served a sentence. -/
structure Released where
  /-- finally convicted of an offence of čl. 3, 4 or 5 -/
  convictedUnderArt3to5 : Bool
  /-- the day the sentence ended -/
  served : Nat
  /-- the first day the law binds the person: 31 March 2023, or the later day of registering residence (čl. 5) -/
  boundFrom : Nat
  /-- the day of the notice of čl. 16 st. 2 -/
  notice : Nat
  /-- twenty years have passed since the sentence when the law begins to bind, without another such offence (čl. 16 st. 3) -/
  dutiesEnded : Bool
  deriving Repr

/-- The first report. -/
structure Report where
  day : Nat
  deriving Repr

inductive Reading where
  | letter
  | laterReleases
  | fromNotice
  deriving Repr, DecidableEq

/-- The last day for the first report. -/
def lastDay : Reading → Released → Nat
  | .fromNotice, s => max s.served s.notice + 15
  | _, s => s.served + 15

/-- Čl. 13 st. 1, first report (quoted above). Conditions: a conviction for an offence of čl. 3 to 5, the sentence served; on `.laterReleases`, the period still open when the law begins to bind. Exception: čl. 16 st. 3. Compliant: a report made while the
law binds the person, not before the end of the sentence, and by the last day. -/
def firstReport (r : Reading) : Norm Released Report :=
  { source :=
      { jurisdiction := .rs, rank := .law
        act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
        gazette := "Službeni glasnik Republike Srpske 28/23", article := "čl. 13 st. 1" }
    enacted := 20230331
    scope := fun s => s.convictedUnderArt3to5 = true ∧ (r = .laterReleases → s.boundFrom ≤ s.served + 15)
    exceptions := [
      { source :=
          { jurisdiction := .rs, rank := .law
            act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
            gazette := "Službeni glasnik Republike Srpske 28/23", article := "čl. 16 st. 3" }
        holds := fun s => s.dutiesEnded = true }]
    deontic := .duty fun s c => s.boundFrom ≤ c.day ∧ s.served ≤ c.day ∧ c.day ≤ lastDay r s }

/-- To the letter, where the duty governs it cannot be met exactly when its 15 days ended before the law began to bind the person. -/
theorem impossible_iff (s : Released) (h : (firstReport .letter).applies s) : ImpossibleDutyAt (firstReport .letter) s ↔ s.served + 15 < s.boundFrom := by
  constructor
  · intro hi
    refine Nat.lt_of_not_le fun hk => hi.2 ⟨s.served + 15⟩ ⟨hk, Nat.le_add_right _ _, Nat.le_refl _⟩
  · intro hlt
    refine ⟨h, fun c hc => ?_⟩
    have hc : s.boundFrom ≤ c.day ∧ s.served ≤ c.day ∧ c.day ≤ s.served + 15 := hc
    omega

theorem letter_applies (s : Released) (h : s.convictedUnderArt3to5 = true) (he : s.dutiesEnded = false) : (firstReport .letter).applies s := by
  refine ⟨⟨h, fun h => Reading.noConfusion h⟩, ?_⟩
  intro e hm
  simp only [firstReport, List.mem_cons, List.not_mem_nil, or_false] at hm
  subst hm
  exact fun h => Bool.noConfusion (he.symm.trans h)

/-- Released on 1 June 2015 (day 151); the law in force on 31 March 2023 (day 3011); told of the duties on 31 May 2023 (day 3072). -/
def witness : Released := ⟨true, 151, 3011, 3072, false⟩

/-- The witness in words: a person convicted under the former criminal code of a sexual offence against a child was released on 1 June 2015. After 31 March 2023 they are entered in the Register from the criminal record (čl. 4) and told that čl. 13 binds
them. The 15 days for the first report ended on 16 June 2015, almost eight years before there was this law. -/
theorem defect : ImpossibleDuty (firstReport .letter) :=
  ⟨witness, (impossible_iff _ (letter_applies _ rfl rfl)).2 (by decide)⟩

/-- A second case (čl. 5): a person convicted in another legal order and released on 1 June 2020 (day 1978) registers residence in Republika Srpska on 1 February 2024 (day 3318). -/
theorem defect_newcomer : ImpossibleDuty (firstReport .letter) :=
  ⟨⟨true, 1978, 3318, 3349, false⟩, (impossible_iff _ (letter_applies _ rfl rfl)).2 (by decide)⟩

/-! ## Controls -/

/-- If the first report is owed only where its period was still open, the duty can always be met. -/
theorem not_defect_if_later_releases : ¬ ImpossibleDuty (firstReport .laterReleases) :=
  fun ⟨s, ha, hu⟩ => hu ⟨s.served + 15⟩ ⟨ha.1.2 rfl, Nat.le_add_right _ _, Nat.le_refl _⟩

/-- If the 15 days run from the notice, which comes after the law binds the person, the duty can be met. -/
theorem not_defect_if_from_notice (s : Released) (h : s.boundFrom ≤ s.notice) : ¬ ImpossibleDutyAt (firstReport .fromNotice) s := by
  refine fun hi => hi.2 ⟨max s.served s.notice + 15⟩ ⟨?_, ?_, Nat.le_refl _⟩ <;> show _ ≤ max s.served s.notice + 15 <;> omega

/-- To the letter, a person released once the law binds them can report in time. -/
theorem met_if_released_later (s : Released) (h : s.boundFrom ≤ s.served) : ¬ ImpossibleDutyAt (firstReport .letter) s :=
  fun hi => hi.2 ⟨s.served⟩ ⟨h, Nat.le_refl _, Nat.le_add_right _ _⟩

end BihLaw.Findings.Bih4188
