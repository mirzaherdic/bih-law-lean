import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0101 (rejected): supervisory board member employed by another bank: barred only for banks in BiH, with the exception of the persons in st. 3 (ZoB čl. 49 st. 1) vs barred for any other bank, without exception (Odluka o saglasnostima čl. 6 st. 13)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the text in `corpus/` has the amendments
applied) and the FBiH banking agency's Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja
saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih
saglasnosti (Službene novine Federacije BiH 90/17). Examined in MH-334.

The law: 'Član nadzornog odbora ne može biti zaposlenik niti prokurista te banke, a ni druge banke u BiH,
izuzev lica iz stava (3) ovog člana.' (čl. 49 st. 1); st. 3 concerns persons holding more than 50 % of the
shares in each bank. 'Članom nadzornog odbora banke može biti imenovano samo lice koje je dobilo prethodnu
saglasnost Agencije' (čl. 51 st. 1); the Agency 'će odbit zahtjev … ako ocijeni: a) da kandidat … ne ispunjava
uslove iz člana 48. ovog zakona ili b) da banka nije izvršila procjenu kandidata … ili rezultati procjene
kandidata upućuju da on nije primjeren u skladu sa podzakonskim propisom Agencije' (čl. 51 st. 6). The
decision: 'Član nadzornog odbora ne može biti zaposlenik i/ili prokurista te banke niti druge banke.' (čl. 6
st. 13, third sentence); the Agency 'će odbiti zahtjev … ako ocijeni: a) da kandidat … ne ispunjava uslove iz
Zakona i ove odluke' (čl. 6 st. 17 tač. a); the candidate states 'da nije zaposlenik te banke, niti
zaposlenik i/ili prokurista druge banke, izuzev u slučajevima propisanim Zakonom' (čl. 6 st. 14 tač. h).

Why rejected. The candidate reads čl. 49 st. 1 as leaving employees of banks abroad (and the persons of st. 3)
free to sit on the board, so that the decision's wider bar takes away what the law allows (`literal_collides`,
`literal_genuine` record that reading). But čl. 49 st. 1 is a bar ('ne može biti'): what it does not bar it
does not grant. Nothing in the law obliges the general meeting to appoint, or the Agency to approve, any
particular candidate; the Agency 'odlučuje' (čl. 51 st. 5), and the law itself lets it refuse a candidate whom
the assessment shows unsuitable 'u skladu sa podzakonskim propisom Agencije' (čl. 51 st. 6 tač. b). A bank
that does not nominate an employee of another bank, or a general meeting that appoints only someone with
consent who is employed by no other bank, honours both texts in every situation (`compatible`); for any
candidate the decision bars, not appointing them honours both. Whether the Agency may add an
incompatibility the law did not write is a question of the reach of its bylaw-making power (ZoB čl. 48
st. 15, čl. 51 st. 6 tač. b), not a conflict of norms; the decision itself softens it in čl. 6 st. 14 tač. h.

Modelling choices.
* Situation: one candidate for the supervisory board of a bank with its seat in the FBiH, with the facts the
  two bars turn on.
* Conduct: whether the candidate is appointed (and so becomes a member).
* Each bar as a duty: appointed only if not barred.
-/

namespace BihLaw.Findings.Bih0101

/-- A candidate for the supervisory board of a bank with its seat in the FBiH. -/
structure Case where
  /-- Employee or procurator of the same bank. -/
  employedHere : Bool
  /-- Employee or procurator of another bank in BiH. -/
  employedOtherBiH : Bool
  /-- Employee or procurator of a bank outside BiH. -/
  employedAbroad : Bool
  /-- A person of čl. 49 st. 3 (holds more than 50 % of the shares in each bank). -/
  majorityHolder : Bool
  deriving Repr

/-- Conduct: the candidate is appointed to the supervisory board. -/
abbrev Appointed := Bool

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- The law's bar: employed by this bank or another bank in BiH, and not a person of st. 3. -/
def lawBarred (s : Case) : Prop :=
  (s.employedHere = true ∨ s.employedOtherBiH = true) ∧ s.majorityHolder = false

/-- The decision's bar: employed by this bank or any other bank. -/
def decisionBarred (s : Case) : Prop :=
  s.employedHere = true ∨ s.employedOtherBiH = true ∨ s.employedAbroad = true

/-- ZoB čl. 49 st. 1: "Član nadzornog odbora ne može biti zaposlenik niti prokurista te banke, a ni druge
banke u BiH, izuzev lica iz stava (3) ovog člana."

Conditions encoded: a candidate for the board of a bank (the type). Compliant: not appointed where barred. -/
def lawBar : Norm Case Appointed :=
  { source := zobSource "čl. 49 st. 1"
    scope := fun _ => True
    deontic := .duty fun s c => c = true → ¬ lawBarred s }

/-- Decision čl. 6 st. 13 (third sentence): "Član nadzornog odbora ne može biti zaposlenik i/ili prokurista te
banke niti druge banke."; with st. 17 tač. a (refusal of consent) and the law's čl. 51 st. 1.

Conditions encoded: a candidate for the board of a bank of the FBiH (the type). Compliant: not appointed where
barred. -/
def decisionBar : Norm Case Appointed :=
  { source := odlukaSource "čl. 6 st. 13"
    scope := fun _ => True
    deontic := .duty fun s c => c = true → ¬ decisionBarred s }

/-- ZoB čl. 49 st. 1 read as an entitlement (the candidate's reading): a candidate the law does not bar may
be appointed. -/
def literalPermission : Norm Case Appointed :=
  { source := zobSource "čl. 49 st. 1"
    scope := fun s => ¬ lawBarred s
    deontic := .permission fun _ c => c = true }

/-- An employee of the foreign parent bank, nominated to the board of its FBiH subsidiary. -/
def parentEmployee : Case :=
  { employedHere := false, employedOtherBiH := false, employedAbroad := true, majorityHolder := false }

theorem literal_collides : Collide literalPermission decisionBar parentEmployee :=
  ⟨Norm.applies_of_no_exceptions rfl (fun ⟨h, _⟩ => by
      rcases h with h | h <;> exact Bool.noConfusion h),
    Norm.applies_of_no_exceptions rfl trivial,
    ⟨true, rfl, fun h => h rfl (Or.inr (Or.inr rfl))⟩⟩

/-- On that reading the collision would be genuine: a bylaw against its law, neither yielding. -/
theorem literal_genuine : GenuineConflict literalPermission decisionBar :=
  ⟨parentEmployee, literal_collides, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Why rejected: both are bars. For every candidate, not appointing a barred one (in particular, not
appointing at all) honours both texts; neither obliges an appointment. -/
theorem compatible (s : Case) : ¬ Collide lawBar decisionBar s :=
  fun ⟨_, _, h⟩ => h false ⟨fun h => Bool.noConfusion h, fun h => Bool.noConfusion h⟩

/-- And a candidate employed by no bank may be appointed under both. -/
theorem both_allow_unemployed (s : Case) (h1 : s.employedHere = false) (h2 : s.employedOtherBiH = false)
    (h3 : s.employedAbroad = false) :
    (∀ c, c = true → ¬ lawBarred s) ∧ (∀ c, c = true → ¬ decisionBarred s) := by
  refine ⟨fun _ _ ⟨h, _⟩ => ?_, fun _ _ h => ?_⟩
  · rcases h with h | h
    · rw [h1] at h; exact Bool.noConfusion h
    · rw [h2] at h; exact Bool.noConfusion h
  · rcases h with h | h | h
    · rw [h1] at h; exact Bool.noConfusion h
    · rw [h2] at h; exact Bool.noConfusion h
    · rw [h3] at h; exact Bool.noConfusion h

end BihLaw.Findings.Bih0101
