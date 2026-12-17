import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0166 (rejected): private practice may suspend work and needs a ruling only after 30 working days (FBiH Zakon o zdravstvenoj zaštiti čl. 173 st. 1, 3, 4, 6) vs a fine for suspending work without the cantonal minister's ruling (čl. 229 st. 1 tač. 8)

Zakon o zdravstvenoj zaštiti (FBiH; Službene novine Federacije BiH 46/10, 75/13; not an official consolidated text,
46/10 with 75/13 applied, which replaces only čl. 53). Formalized in MH-451.

čl. 173: '(1) Zdravstveni radnici koji obavljaju privatnu praksu mogu privremeno obustaviti rad. (2) Rad se može
privremeno obustaviti zbog bolesti, ako je zdravstveni radnik izabran ili imenovan na stalnu dužnost u određenim
organima vlasti, … ili zbog drugoga opravdanog razloga. (3) O toj činjenici zdravstveni radnik obavezan je
obavijestiti nadležnog kantonalnog ministra, ako je odsutan više od 30 radnih dana neprekidno u toku godine.
(4) Zdravstveni radnik obavezan je podnijeti zahtjev za privremenom obustavom rada najkasnije u roku od osam dana od
isteka roka iz stava 3. ovog člana, … (5) Privremena obustava rada može trajati najduže četiri godine.
(6) Nadležni kantonalni ministar donosi rješenje o privremenoj obustavi rada.'

čl. 229 st. 1: 'Novčanom kaznom od 300,00 do 1.500,00 KM biće kažnjen za prekršaj privatni zdravstveni radnik ako:
… 8) privremeno obustavi rad bez rješenja nadležnog kantonalnog ministra (član 173. ovog zakona);'.

Two readings of tač. 8.
* Literally (`Reading.literal`), every suspension without the minister's ruling is an offence. A doctor ill for
  20 working days, whom čl. 173 st. 3–4 asks for nothing, commits it (`literal_collides`). Worse, so does every
  worker who complies with čl. 173 to the letter: the request is due only after more than 30 working days of
  absence (st. 3–4) and the ruling can come only after the request (st. 6), so each one who is absent that long
  and files in time is suspended without a ruling until it comes (`literal_punishes_compliance`, even with čl. 173
  read in full).
* With its bracket (`Reading.contraryTo173`), tač. 8 sanctions a suspension without the ruling čl. 173 calls for:
  an absence beyond 30 working days with no request in the time of st. 4, or kept up after the request is refused.
  The bracket names the provision breached, as the other points of čl. 229 st. 1 do ('(član 171. ovog zakona)'
  for the substitute of tač. 6, 'postupi suprotno odredbi člana 172.' in tač. 7); and čl. 171 ('u slučaju
  odsutnosti ili privremene obustave rada') tells a short absence from a suspension. Read so, čl. 173 read in
  full and tač. 8 never collide (`compatible`).

The literal reading would punish the conduct čl. 173 st. 3–4 prescribes; the bracket reading is the act's. The
finding is rejected, as BIH-0151, BIH-0155 and BIH-0163 were on the act's reading. (The Brčko act words the
offence 'privremeno obustavi rad suprotno članu 147', the reconciled wording.)

Modelling choices.
* Situation: a private health worker's suspension on a ground čl. 173 st. 2 names expressly (illness, public
  office, a consular or diplomatic post), shorter than four years (st. 5): the working days of continuous absence
  in the year, whether the time for the request (st. 4) has run, whether the request was filed in time, and the
  minister's ruling (none yet, granted, refused). 'drugoga opravdanog razloga' (an open term) is left out of the
  situation type, which removes no case of the claim and applies to both norms alike.
* Conduct: the worker stays suspended or works.
* čl. 173 is a permission, written twice: st. 1–2 alone (`art173Literal`) and read with st. 3, 4 and 6
  (`art173`). tač. 8 is a prohibition (a duty to work), on each reading.
-/

namespace BihLaw.Findings.Bih0166

/-- The grounds čl. 173 st. 2 names expressly. -/
inductive Ground where
  | illness
  /-- 'izabran ili imenovan na stalnu dužnost u određenim organima vlasti, ako za taj rad prima plaću'. -/
  | publicOffice
  /-- 'ako se zaposli u konzularnom ili diplomatskom predstavništvu'. -/
  | mission
  deriving Repr, DecidableEq

/-- The minister's ruling on the suspension (čl. 173 st. 6). -/
inductive Ruling where
  | none
  | granted
  | refused
  deriving Repr, DecidableEq

/-- A private health worker's temporary suspension of work. -/
structure Suspension where
  ground : Ground
  /-- Working days of continuous absence in the year (čl. 173 st. 3). -/
  daysAbsent : Nat
  /-- The eight days of čl. 173 st. 4 after the 30 working days have run. -/
  requestTimeRun : Bool
  /-- The request for suspension was filed within the time of čl. 173 st. 4. -/
  requestFiledInTime : Bool
  ruling : Ruling
  deriving Repr

/-- Whether the worker stays suspended or works. -/
inductive Conduct where
  | suspended
  | working
  deriving Repr, DecidableEq

/-- The readings of čl. 229 st. 1 tač. 8. -/
inductive Reading where
  /-- Any suspension without the minister's ruling. -/
  | literal
  /-- A suspension without the ruling čl. 173 calls for. -/
  | contraryTo173
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- čl. 173 st. 1–2: "Zdravstveni radnici koji obavljaju privatnu praksu mogu privremeno obustaviti rad."; "Rad se
može privremeno obustaviti zbog bolesti, ako je zdravstveni radnik izabran ili imenovan na stalnu dužnost …".

Conditions encoded: a ground of st. 2 (the situation type). Allows: the worker suspends work. -/
def art173Literal : Norm Suspension Conduct :=
  { source := src "čl. 173 st. 1, 2"
    scope := fun _ => True
    deontic := .permission fun _ c => c = .suspended }

/-- čl. 173 read in full: st. 1–2 with st. 3 ("O toj činjenici zdravstveni radnik obavezan je obavijestiti
nadležnog kantonalnog ministra, ako je odsutan više od 30 radnih dana neprekidno u toku godine."), st. 4
("Zdravstveni radnik obavezan je podnijeti zahtjev za privremenom obustavom rada najkasnije u roku od osam dana od
isteka roka iz stava 3. ovog člana") and st. 6 ("Nadležni kantonalni ministar donosi rješenje o privremenoj obustavi
rada.").

Conditions encoded: absent no more than 30 working days, or the suspension granted, or no ruling yet and either
the request filed in time or its time not yet run. Allows: the worker suspends work. -/
def art173 : Norm Suspension Conduct :=
  { source := src "čl. 173 st. 1–4, 6"
    scope := fun s => s.daysAbsent ≤ 30 ∨ s.ruling = .granted ∨
      (s.ruling = .none ∧ (s.requestFiledInTime = true ∨ s.requestTimeRun = false))
    deontic := .permission fun _ c => c = .suspended }

/-- When tač. 8 governs, on each reading. -/
def tac8Scope : Reading → Suspension → Prop
  | .literal, s => s.ruling ≠ .granted
  | .contraryTo173, s => s.ruling ≠ .granted ∧ 30 < s.daysAbsent ∧
      ((s.requestTimeRun = true ∧ s.requestFiledInTime = false) ∨ s.ruling = .refused)

/-- čl. 229 st. 1 tač. 8: "Novčanom kaznom od 300,00 do 1.500,00 KM biće kažnjen za prekršaj privatni zdravstveni
radnik ako: … 8) privremeno obustavi rad bez rješenja nadležnog kantonalnog ministra (član 173. ovog zakona);".

Conditions encoded: literally, no ruling granting the suspension; on the bracket reading, also an absence beyond
30 working days with no request in time, or a refused request. Compliant: the worker works. -/
def tac8 (r : Reading) : Norm Suspension Conduct :=
  { source := src "čl. 229 st. 1 tač. 8"
    scope := tac8Scope r
    deontic := .duty fun _ c => c = .working }

/-- A private doctor ill for 20 working days, who has filed nothing (čl. 173 asks for nothing yet). -/
def shortIllness : Suspension :=
  { ground := .illness, daysAbsent := 20, requestTimeRun := false, requestFiledInTime := false,
    ruling := .none }

/-- On the literal reading čl. 173 st. 1–2 and tač. 8 collide on the short illness. -/
theorem literal_collides : Collide art173Literal (tac8 .literal) shortIllness :=
  ⟨Norm.applies_of_no_exceptions rfl trivial,
    Norm.applies_of_no_exceptions rfl (fun h => Ruling.noConfusion h),
    .suspended, rfl, fun h => Conduct.noConfusion h⟩

/-- On the literal reading tač. 8 collides with čl. 173 read in full for every worker absent more than 30 working
days who filed the request in time and awaits the ruling: the conduct čl. 173 st. 3–4 prescribes. -/
theorem literal_punishes_compliance (s : Suspension) (hf : s.requestFiledInTime = true)
    (hr : s.ruling = .none) : Collide art173 (tac8 .literal) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl (Or.inr (Or.inr ⟨hr, Or.inl hf⟩)),
    Norm.applies_of_no_exceptions rfl ?_, .suspended, rfl, fun h => Conduct.noConfusion h⟩
  show s.ruling ≠ .granted
  rw [hr]; exact fun h => Ruling.noConfusion h

/-- On the bracket reading čl. 173 read in full and tač. 8 never collide. -/
theorem compatible (s : Suspension) : ¬ Collide art173 (tac8 .contraryTo173) s := by
  intro ⟨⟨ha, _⟩, ⟨hb, _⟩, _⟩
  obtain ⟨hng, hd, hc⟩ := hb
  rcases ha with ha | ha | ⟨hn, hf⟩
  · omega
  · exact hng ha
  · rcases hc with ⟨ht, hfi⟩ | hrf
    · rcases hf with hf | hf
      · rw [hf] at hfi; exact Bool.noConfusion hfi
      · rw [hf] at ht; exact Bool.noConfusion ht
    · rw [hn] at hrf; exact Ruling.noConfusion hrf

/-- So, on the act's reading, čl. 173 and čl. 229 st. 1 tač. 8 are in no genuine conflict in any situation. -/
theorem no_genuine (s : Suspension) : ¬ GenuineConflictAt art173 (tac8 .contraryTo173) s :=
  fun h => compatible s h.1

end BihLaw.Findings.Bih0166
