import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-0828: A secondary pupil who transfers in the last two months of teaching: struck off within seven days of the notice of enrolment (Kanton Sarajevo Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 69 st. 3) vs struck off at the latest two months before the end of teaching (čl. 72 st. 1 tač. a, st. 2)

Formalized in MH-814.

Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo (Službene novine Kantona Sarajevo 27/24):
* čl. 69 st. 1: 'Prelazak učenika koji nije posljedica odgojno-disciplinske mjere iz jedne škole u drugu koja ostvaruje isti
  obrazovni program, vrši se na osnovu pisanog akta - prevodnice …'. st. 2: the receiving school notifies the school of
  st. 1 within two days of the enrolment. st. 3: 'Škola iz koje učenik odlazi ispisuje učenika u roku od sedam dana od dana
  prijema obavijesti o upisu učenika u drugu školu.'
* čl. 72 st. 1: 'Učenik se može ispisati iz škole: a) kada prelazi u drugu srednju školu i b) u drugim opravdanim
  slučajevima u skladu sa aktom koji donosi Ministarstvo.' st. 2: 'Učenik iz stava (1) ovog člana može se ispisati iz škole
  najkasnije dva mjeseca prije završetka nastave u drugom polugodištu.' st. 3: 'Maloljetnog učenika ispisuju roditelji, a
  punoljetni učenik ispisuje se sam …'.
* Context: čl. 1 st. 1 tač. a: 'škola' is a primary or a secondary school; čl. 115 st. 3 tač. g: the teachers' council
  considers transfers 'iz jedne srednje škole u drugu shodno čl. 69., 70. i 71.', so čl. 69 reaches secondary schools;
  čl. 44 st. 5: the teaching year ends 'najkasnije do 30. juna', unless the school calendar provides otherwise.

Modelling choices.
* Situation: a pupil who moves from one school of the canton to another. The other cases of čl. 72 st. 1 (tač. b, left to
  an act of the Ministry) are outside the situation type, for both norms alike.
* Conduct: the day the school the pupil leaves strikes the pupil off, if it does (`Option Date`).
* čl. 69 st. 3: the seven days are counted from the notice, so striking off before the notice is not what it asks.
* čl. 72 st. 2 is read as a limit on striking off: after the last day no pupil of st. 1 may be struck off. 'Dva mjeseca' are
  calendar months. St. 2 is worded impersonally, so it binds whoever strikes the pupil off: st. 3 (parents, the adult
  pupil) says who asks for it, čl. 69 st. 3 says the school does it, and both speak of the one 'ispis' of that pupil.
* čl. 72 reaches pupils of secondary schools: tač. a says 'u drugu srednju školu'.
* Priority: one act; no clause of either article names the other. The conditions cross: a primary transfer is only under
  čl. 69, a move to a school with another programme only under čl. 72. This rests on the reading that čl. 72 leaves
  primary pupils out. Were they within it (as 'drugi opravdani slučajevi' of tač. b), čl. 69 st. 3 would be the
  narrower rule and prevail: `settled_if_all_transfers`.
* The harmonizing reading, that čl. 72 st. 2 forbids the transfer itself in the last two months, is not written in the act:
  st. 2 speaks of 'ispisati', and neither čl. 69 nor čl. 72 forbids the other school to enrol the pupil.
-/

namespace BihLaw.Findings.Bih0828

/-- A pupil who moves from one school of Kanton Sarajevo to another. -/
structure Transfer where
  /-- The move is from one secondary school to another ('u drugu srednju školu', čl. 72 st. 1 tač. a). -/
  secondary : Bool
  /-- The other school 'ostvaruje isti obrazovni program' (čl. 69 st. 1). -/
  sameProgramme : Bool
  /-- The move is a 'posljedica odgojno-disciplinske mjere' (čl. 69 st. 1). -/
  disciplinary : Bool
  /-- The day the school the pupil leaves received the notice of enrolment (čl. 69 st. 2, 3), if it did. -/
  notice : Option Date
  /-- The last day of teaching in the second half-year. -/
  teachingEnds : Date
  deriving Repr, DecidableEq

/-- The same day two calendar months earlier (the last day of that month if it is shorter). -/
def twoMonthsBefore (d : Date) : Date :=
  let y := if 2 < d.month then d.year else d.year - 1
  let m := if 2 < d.month then d.month - 2 else d.month + 10
  { year := y, month := m, day := min d.day (Date.daysIn y m) }

def ksSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24",
    article := article }

/-- The conditions of čl. 69 st. 3, read with st. 1 and 2: a transfer to a school with the same programme, not the
consequence of a disciplinary measure, and the notice of enrolment received. -/
def strikeOffScope (t : Transfer) : Prop :=
  t.sameProgramme = true ∧ t.disciplinary = false ∧ t.notice.isSome = true

instance (t : Transfer) : Decidable (strikeOffScope t) := by unfold strikeOffScope; infer_instance

/-- čl. 69 st. 3: 'Škola iz koje učenik odlazi ispisuje učenika u roku od sedam dana od dana prijema obavijesti o upisu
učenika u drugu školu.'

Compliant: the pupil is struck off on a day from the notice to the seventh day after it. -/
def strikeOff : Norm Transfer (Option Date) :=
  { source := ksSource "čl. 69 st. 3"
    scope := strikeOffScope
    deontic := .duty fun t c => ∃ n d, t.notice = some n ∧ c = some d ∧ n ≤ d ∧ d ≤ n.addDays 7 }

/-- čl. 72 st. 1 tač. a and st. 2: a pupil 'kada prelazi u drugu srednju školu' 'može se ispisati iz škole najkasnije dva
mjeseca prije završetka nastave u drugom polugodištu.'

Conditions encoded: a move to another secondary school. Compliant: the pupil is not struck off after the day two months
before the end of teaching. -/
def latestDay : Norm Transfer (Option Date) :=
  { source := ksSource "čl. 72 st. 2"
    scope := fun t => t.secondary = true
    deontic := .duty fun t c => ∀ d, c = some d → d ≤ twoMonthsBefore t.teachingEnds }

/-- Witness: a second-year gymnasium pupil who moves house in May 2026 and enrols in another gymnasium with the same
programme; the first gymnasium receives the notice on 21 May. Teaching is taken to end on 30 June 2026, the latest day
čl. 44 st. 5 allows: an earlier end only moves the last day of čl. 72 st. 2 further back. -/
def witness : Transfer :=
  { secondary := true, sameProgramme := true, disciplinary := false,
    notice := some ⟨2026, 5, 21⟩, teachingEnds := ⟨2026, 6, 30⟩ }

/-- With teaching ending on 30 June, the last day for striking off is 30 April. -/
theorem last_day : twoMonthsBefore witness.teachingEnds = ⟨2026, 4, 30⟩ := by decide

/-- A primary pupil's transfer with the same programme and notice: only čl. 69 reaches it. -/
def primaryTransfer : Transfer := { witness with secondary := false }

/-- A move to a secondary school with another programme: only čl. 72 reaches it. -/
def otherProgramme : Transfer := { witness with sameProgramme := false }

/-- In the witness the two duties cannot both be met: čl. 69 st. 3 needs a day from 21 May on, čl. 72 st. 2 none after
30 April. -/
theorem clash : Deontic.Clash strikeOff.deontic latestDay.deontic witness := by
  intro c ⟨⟨n, d, hn, hd, h1, _⟩, h2⟩
  have hn' : n = ⟨2026, 5, 21⟩ := (Option.some.inj hn).symm
  subst hn'
  have h3 : d ≤ twoMonthsBefore witness.teachingEnds := h2 d hd
  rw [last_day] at h3
  exact absurd (Nat.le_trans (Date.le_def.1 h1) (Date.le_def.1 h3)) (by decide)

/-- The school must strike the pupil off between 21 and 28 May 2026 (čl. 69 st. 3), and no pupil who moves to another
secondary school may be struck off after 30 April (čl. 72 st. 2). One act, no clause between the articles, and the
conditions cross: genuine. -/
theorem conflict : GenuineConflict strikeOff latestDay :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by decide : strikeOffScope witness),
      Norm.applies_of_no_exceptions rfl rfl, clash⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := primaryTransfer) (by decide : strikeOffScope primaryTransfer)
        (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := otherProgramme) rfl (by decide : ¬ strikeOffScope otherProgramme))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: with the notice on 10 March 2026, striking the pupil off on 12 March honours both. -/
theorem no_clash_in_march :
    ¬ Deontic.Clash strikeOff.deontic latestDay.deontic { witness with notice := some ⟨2026, 3, 10⟩ } := by
  intro h
  refine h (some ⟨2026, 3, 12⟩) ⟨⟨⟨2026, 3, 10⟩, ⟨2026, 3, 12⟩, rfl, rfl, by decide, by decide⟩, ?_⟩
  intro d hd
  have hd' : d = ⟨2026, 3, 12⟩ := (Option.some.inj hd).symm
  subst hd'
  decide

/-- Control: a primary pupil's transfer in May is only under čl. 69. -/
theorem no_collision_primary : ¬ Collide strikeOff latestDay primaryTransfer :=
  fun ⟨_, ⟨h, _⟩, _⟩ => Bool.noConfusion h

/-- čl. 72 st. 2 on the other reading of its reach: every pupil who moves to another school, primary pupils too. -/
def latestDayAllTransfers : Norm Transfer (Option Date) :=
  { latestDay with scope := fun _ => True }

/-- On that reading čl. 69 st. 3 is the narrower rule, and the collision is settled for it (lex specialis). The conflict
rests on čl. 72 leaving primary pupils out. -/
theorem settled_if_all_transfers : Settled strikeOff latestDayAllTransfers :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, otherProgramme, trivial, (by decide : ¬ strikeOffScope otherProgramme)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih0828
