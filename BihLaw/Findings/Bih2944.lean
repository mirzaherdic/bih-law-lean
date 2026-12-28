import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2944: owner who refuses to receive a document in a weapons procedure: notice board, served after 15 days (Kanton 10 Zakon o oružju i streljivu čl. 82 st. 2, 3) vs left at the home or workplace or fixed to the door, served at once (FBiH Zakon o upravnom postupku čl. 93)

Formalized in MH-2048, decided alike with BIH-2790 (Unsko-sanski kanton, MH-1985): čl. 82 has the same words.

**The cantonal law**: Zakon o oružju i streljivu Hercegbosanske županije, Narodne novine Hercegbosanske županije 7/26, in force 19. 5. 2026.
* čl. 82 st. 1: 'Na sva pitanja postupka koja nisu uređena ovim zakonom primjenjuju se odredbe Zakona o upravnom postupku.'
* čl. 82 st. 2: 'U slučajevima kada vlasnik oružja ne obavijesti nadležnu policijsku postaju o promjeni adrese ili ga na adresi na kojoj je prijavljen nije
  moguće pronaći ili odbija prijem pismena i u svim drugim slučajevima u kojima nije moguće uručenje, dostavljanje pismena obavlja se putem oglasne table
  nadležne policijske postaje u kojoj se vodi postupak.'
* čl. 82 st. 3: 'Dostavljanje se smatra izvršenim poslije isteka 15 dana od dana stavljanja pismena na oglasnu tablu.'
* čl. 82 st. 4: 'Protiv rješenja donesenih na temelju ovog zakona, može se izjaviti žalba Ministarstvu u roku od 15 dana od dana prijema rješenja.'

**The federal law** ("ZUP"): Zakon o upravnom postupku, Službene novine Federacije BiH 2/98, 48/99, 61/22.
* čl. 93 st. 1: 'Ako osoba kojoj je pismeno upućeno … bez zakonskog razloga odbije da primi pismeno, … dostavljač će pismeno ostaviti u stanu ili na radnom
  mjestu gdje je ta osoba zaposlena ili će pismeno pribiti na vrata stana ili prostorije gdje je zaposlena.'
* čl. 93 st. 2: '… dostavljač će zabilježiti na dostavnici datum, sat i razlog odbijanja prijema, kao i mjesto gdje je pismeno ostavio, i time se smatra da je
  dostavljanje izvršeno.'
* čl. 1 st. 1: the ZUP binds 'organi uprave kantona'; st. 2: 'Nadležna tijela kantona mogu donositi dopunska pravila upravnog postupka, koja moraju biti
  sukladna ovom zakonu.'
* čl. 2: 'Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom, urediti drukčije …'; čl. 3 likewise.

**The collision.** The conduct is how the police station serves one document and on which day it treats it as served. It could do both acts, leave the
document at the door and put it on the board, so the ways of service alone do not collide. The day does: under the ZUP the document is served on the day of
the refusal, under the cantonal law more than 15 days after it was put on the board, which is not before the refusal. The 15 days for an
appeal (čl. 82 st. 4 of the cantonal law) start on different days (`twentieth_day`).

**Why the ZUP does not give way.** Čl. 2 and 3 make room for a federal law only (`yields`), and čl. 1 st. 2 admits cantonal rules that agree with it. If a
cantonal law counted, the pair would be settled for it (`settled_if_cantonal_law_counts`). This is not the question of ZUP čl. 227 ('ako zakonom nije
drugačije određeno'): čl. 93 has no such words.

**The reading not taken.** 'i u svim drugim slučajevima u kojima nije moguće uručenje' could limit the board to a refusal where the document cannot be
left or fixed either (no home or workplace known); then nothing collides (`no_conflict_if_only_when_leaving_fails`). Against it: 'drugim' counts every
refusal among the cases in which handing over is not possible, and st. 1 applies the ZUP only to what this law does not regulate.

**Left out.** The unknown or changed address: ZUP čl. 92 and 94 use the board too, with the same 15 days. A refusal by a member of the household.

**Priority.** Two legal orders (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih2944

/-- An attempt to hand a document of a weapons procedure to a weapon owner. Days are counted from the day of the attempt (day 0). -/
structure Attempt where
  /-- The addressee owns a weapon ('vlasnik oružja') and is a party to the procedure under the cantonal law. -/
  owner : Bool
  /-- The addressee refuses the document. -/
  refuses : Bool
  /-- There is a lawful reason to refuse. -/
  lawfulReason : Bool
  /-- The server can leave the document at the home or workplace or fix it to the door. -/
  canLeave : Bool
  deriving Repr, DecidableEq

/-- What the station does with the document. -/
structure Service where
  /-- Left at the home or workplace, or fixed to the door, at the refusal. -/
  leftOrFixed : Bool
  /-- The day it was put on the notice board, if it was. -/
  postedOn : Option Nat
  /-- The day on which the station treats the document as served. -/
  servedOn : Nat
  deriving Repr, DecidableEq

def cantonalSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o oružju i streljivu Hercegbosanske županije",
    gazette := "Narodne novine Hercegbosanske županije 7/26", article := "čl. 82 st. 2, 3" }

def federalSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- Kanton 10 čl. 82 st. 2 and 3 (quoted above). Conditions: a weapon owner who refuses the document. Compliant: put on the board, and served when 15 days from that
day have passed. -/
def noticeBoard : Norm Attempt Service :=
  { source := cantonalSource
    scope := fun s => s.owner = true ∧ s.refuses = true
    deontic := .duty fun _ c => ∃ d, c.postedOn = some d ∧ d + 15 < c.servedOn }

/-- ZUP čl. 93 (quoted above). Conditions: the addressee refuses without a lawful reason, and there is a place to leave the document. Compliant: left or fixed
at the refusal, and served by that, on the same day. It makes room for a special federal law only (čl. 2, 3). -/
def leftAtDoor : Norm Attempt Service :=
  { source := federalSource "čl. 93"
    scope := fun s => s.refuses = true ∧ s.lawfulReason = false ∧ s.canLeave = true
    yields := fun src => src.rank = .law ∧ src.jurisdiction = .fbih
    deontic := .duty fun _ c => c.leftOrFixed = true ∧ c.servedOn = 0 }

/-- The owner of a pistol refuses, without a reason, the decision that takes the weapon away, at the door of the home. -/
def witness : Attempt := { owner := true, refuses := true, lawfulReason := false, canLeave := true }

/-- In `witness` the ZUP has the document left at the door and served that day; the cantonal law has it put on the board and served when 15 days have passed.
Even a station that does both acts must choose the day. -/
theorem conflict : GenuineConflict noticeBoard leftAtDoor := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id (fun h => Jurisdiction.noConfusion h.2)⟩
  rintro c ⟨⟨d, _, hd⟩, _, h0⟩
  rw [h0] at hd
  exact Nat.not_lt_zero _ hd

/-! ## Controls -/

/-- The two ways of service alone can be combined: only the day collides. -/
theorem both_ways_possible : ∃ c : Service, c.leftOrFixed = true ∧ c.postedOn = some 0 := ⟨⟨true, some 0, 0⟩, rfl, rfl⟩

/-- If ZUP čl. 2 and 3 made room for a cantonal law too, the pair would be settled for it. -/
theorem settled_if_cantonal_law_counts : Settled noticeBoard { leftAtDoor with yields := fun src => src.rank = .law } := by
  have order : Jurisdiction.fbih ≠ .canton "10" := fun h => Jurisdiction.noConfusion h
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hβ
  cases β with
  | specialis => exact order hβ.1
  | posterior => exact order hβ.1
  | superior =>
    rcases hβ.1 with h | h | h
    · exact order h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases hβ with h | h
    · exact h
    · exact order h.2.1

/-- The cantonal rule if it reached a refusal only where the document cannot be left either. -/
def boardOnlyWhenLeavingFails : Norm Attempt Service :=
  { noticeBoard with exceptions := [{ source := cantonalSource, holds := fun s => s.canLeave = true }] }

theorem no_conflict_if_only_when_leaving_fails : ¬ GenuineConflict boardOnlyWhenLeavingFails leftAtDoor :=
  fun ⟨_, h, _⟩ => h.1.2 _ (List.Mem.head _) h.2.1.1.2.2

/-- An appeal on `day` is in time when no more than 15 days have passed since the service (čl. 82 st. 4). -/
def inTime (c : Service) (day : Nat) : Prop := day ≤ c.servedOn + 15

/-- What hangs on it: an appeal on the twentieth day after the refusal is late if the document was served at the door, and in time if it was served through the
board. -/
theorem twentieth_day (c1 c2 : Service) (h1 : c1.servedOn = 0) (h2 : ∃ d, c2.postedOn = some d ∧ d + 15 < c2.servedOn) :
    ¬ inTime c1 20 ∧ inTime c2 20 := by
  obtain ⟨d, _, h⟩ := h2
  unfold inTime
  omega

end BihLaw.Findings.Bih2944
