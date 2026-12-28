import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3663: an official who for a bribe of over 50.000 KM breaks their duty: one to ten years and a fine (Brčko Krivični zakon čl. 376b st. 5) vs at least three years (čl. 377 st. 3)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2655.

The law: 'Ko u vršenju službene dužnosti u … bilo kojem organu koji se u cijelosti ili djelimično finansira iz javnih sredstava na nivou Brčko distrikta Bosne i Hercegovine,
učini nešto što inače ne bi smio učiniti ili propusti da učini nešto što bi inače bio dužan učiniti, kad ne bi bilo novca … ili druge materijalne ili nematerijalne koristi …
za sebe ili za drugoga, …, bez obzira kada je takav neprikladan podsticaj zaprimljen ili obećan, kaznit će se kaznom zatvora od jedne do deset godina i novčanom kaznom.'
(čl. 376b st. 5). 'Službeno ili odgovorno lice u Brčko distriktu Bosne i Hercegovine koje iskorištavanjem svog službenog položaja ili ovlasti, prekoračivši granice svoje
službene ovlasti ili ne obavivši svoje službene dužnosti, pribavi sebi ili drugome kakvu korist, drugome nanese kakvu štetu ili teže povrijedi prava drugoga …' (čl. 377
st. 1); 'Ako je krivičnim djelom iz stava 1 ovoga člana pribavljena imovinska korist koja prelazi 50.000 KM, počinilac će se kazniti kaznom zatvora najmanje tri godine.' (st. 3).

Modelling choices.
* Is čl. 376b st. 5 special at every amount? Its conditions are not narrower than those of čl. 377 st. 3 (a small bribe), and not even than those of st. 1: a duty broken for a
  promise that is never kept brings no benefit and need not harm anyone (`not_special_to_basic_form`). No clause gives it priority. If it displaced čl. 377 all the same,
  nothing would collide: `no_collision_if_special_at_every_amount`.
* Is the bribe a benefit obtained by the abuse, or only its price? Čl. 377 st. 1 says 'kakvu korist', whatever its source, and the witness is paid once the unlawful act is
  done, as agreed. If a bribe did not count, čl. 377 st. 3 would not reach the witness (`outside_377_if_bribe_is_price`), but would where the payer gains as much
  (`conflict_if_bribe_is_price`).
* The fine that čl. 376b adds is left out; the bands of prison collide without it. 'Najmanje tri godine' runs to the general maximum of 20 years.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the main witness sentence is above a ceiling.
* One offence described twice (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same official, the same breach of duty, the same money and
  the same harm to the office, in one chapter. Were they two, nothing would collide: `no_collision_if_two`.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide. Prison lasts from 30 days, written as one month, to 20 years (čl. 43 st. 1).
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence; the conditions cross, so specialis does not
  order them either.
-/

namespace BihLaw.Findings.Bih3663

/-- An article of the Krivični zakon. -/
def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A person breaks a duty of office. Amounts in KM. -/
structure Case where
  /-- They perform official duty in a body financed wholly or partly from public funds at the level of the District (čl. 376b st. 5). -/
  districtBody : Bool
  /-- They are an official or responsible person in the District and use their position or powers (čl. 377 st. 1). -/
  usesPosition : Bool
  /-- They do what they may not do or omit what they must do. -/
  breach : Bool
  /-- In doing so they exceed the limits of their powers or leave their duty undone ('prekoračivši granice … ili ne obavivši …', čl. 377 st. 1). -/
  outsidePowers : Bool
  /-- They would not have done so but for a benefit received or promised (čl. 376b st. 5). -/
  bought : Bool
  /-- The bribe actually received for the breach. -/
  bribe : Nat
  /-- Any other property gain obtained by the breach, for themselves or another. -/
  otherGain : Nat
  /-- Another is harmed or their right more gravely violated (čl. 377 st. 1). -/
  harmsAnother : Bool
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool

/-- The offence of čl. 377 st. 1. -/
def Abuse (s : Case) : Prop :=
  s.usesPosition = true ∧ s.outsidePowers = true ∧ (0 < s.bribe + s.otherGain ∨ s.harmsAnother = true)

/-- Čl. 376b st. 5, quoted above: the court must stay within one to ten years (with mitigation from three months, čl. 51 st. 1 tač. d). -/
def boughtBreach : Norm Case Nat :=
  { source := kzSource "čl. 376b st. 5"
    scope := fun s => s.districtBody = true ∧ s.breach = true ∧ s.bought = true
    deontic := .duty fun s m => (if s.mitigated then 3 else 12) ≤ m ∧ m ≤ 120 }

/-- Čl. 377 st. 3 with st. 1, quoted above: the court may impose three to 20 years. -/
def abuse3 : Norm Case Nat :=
  { source := kzSource "čl. 377 st. 1, 3"
    scope := fun s => Abuse s ∧ 50000 < s.bribe + s.otherGain
    deontic := .permission fun _ m => 36 ≤ m ∧ m ≤ 240 }

/-- Witness: an official of a department of the District issues an unlawful licence and, as agreed, is then paid 60 000 KM. -/
def witness : Case :=
  { districtBody := true, usesPosition := true, breach := true, outsidePowers := true, bought := true, bribe := 60000, otherGain := 0, harmsAnother := false, mitigated := false }

/-- The same for 500 KM: čl. 376b st. 5 only, as against čl. 377 st. 3. -/
def smallBribe : Case := { witness with bribe := 500 }

/-- An official who by abuse obtains 60 000 KM, bribed by nobody: čl. 377 only. -/
def nobodyPays : Case := { witness with bought := false, bribe := 0, otherGain := 60000 }

/-- The witness in words: an official of a department of the District issues a licence they may not issue, for 60 000 KM paid once it is issued. They broke their duty for a benefit
(čl. 376b st. 5) and by abuse of position obtained a gain over 50 000 KM (čl. 377 st. 3). Twelve years are allowed by the second and above the ceiling of the first.
One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict abuse3 boughtBreach :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      144, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := nobodyPays) ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := smallBribe) ⟨rfl, rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other direction: two years -/

/-- Čl. 376b st. 5 as the court's choice within its band. -/
def boughtBreachChoice : Norm Case Nat :=
  { boughtBreach with deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 120 }

/-- Čl. 377 st. 3 as a bound; with mitigation the floor is one year (čl. 51 st. 1 tač. b). -/
def abuse3Bound : Norm Case Nat :=
  { abuse3 with deontic := .duty fun s m => (if s.mitigated then 12 else 36) ≤ m ∧ m ≤ 240 }

/-- Without mitigating circumstances two years are allowed by čl. 376b st. 5 and below the floor of čl. 377 st. 3. -/
theorem conflict_lower : GenuineConflict boughtBreachChoice abuse3Bound :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩,
      24, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := smallBribe) ⟨rfl, rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of (t := nobodyPays) ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- Čl. 376b st. 5 is not even narrower than the basic form of čl. 377: a duty broken for a promise that is never kept. -/
theorem not_special_to_basic_form : ∃ s, boughtBreach.scope s ∧ ¬ Abuse s :=
  ⟨{ witness with bribe := 0 }, ⟨rfl, rfl, rfl⟩,
    fun h => h.2.2.elim (fun h => absurd h (by decide)) (fun h => Bool.noConfusion h)⟩

/-- Čl. 377 st. 3 if čl. 376b st. 5 displaced it whatever the amount. -/
def abuse3IfDisplaced : Norm Case Nat :=
  { abuse3 with exceptions := [{ source := kzSource "čl. 376b st. 5", holds := boughtBreach.scope }] }

theorem no_collision_if_special_at_every_amount (s : Case) : ¬ Collide abuse3IfDisplaced boughtBreach s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- Čl. 377 st. 3 if a bribe were only the price of the abuse and no benefit obtained by it. -/
def abuse3IfBribeIsPrice : Norm Case Nat :=
  { abuse3 with scope := fun s => Abuse s ∧ 50000 < s.otherGain }

theorem outside_377_if_bribe_is_price : ¬ abuse3IfBribeIsPrice.applies witness :=
  fun h => absurd h.1.2 (by decide)

/-- The witness when the licence also brings the company that paid for it 60 000 KM of unlawful gain ('pribavi sebi ili drugom', čl. 377 st. 1). -/
def payerGains : Case := { witness with otherGain := 60000 }

/-- So the finding does not rest on a bribe being a benefit obtained by the abuse: with a gain of the payer the bands collide also when
the bribe is only the price. Such a gain could be a harm that čl. 376b leaves out, which `witness` avoids. -/
theorem conflict_if_bribe_is_price : GenuineConflict abuse3IfBribeIsPrice boughtBreach :=
  ⟨payerGains,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      144, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := nobodyPays) ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := witness) ⟨rfl, rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for the first norm. -/
structure Fixing where
  first : Bool
  punishment : Nat

/-- The first band, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := abuse3.source
    scope := abuse3.scope
    exceptions := abuse3.exceptions
    deontic := .permission fun _ f => f.first = true ∧ 36 ≤ f.punishment ∧ f.punishment ≤ 240 }

/-- The second band, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := boughtBreach.source
    scope := boughtBreach.scope
    exceptions := boughtBreach.exceptions
    deontic := .duty fun s f => f.first = false → (if s.mitigated then 3 else 12) ≤ f.punishment ∧ f.punishment ≤ 120 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3663
