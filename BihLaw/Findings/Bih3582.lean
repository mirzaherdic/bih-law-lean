import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3582: an official who for a bribe of over 50.000 KM breaks their duty: one to ten years and a fine (čl. 219b st. 5) vs at least three years (čl. 220 st. 3)

The Krivični zakon Bosne i Hercegovine (37/03 with the amending acts to 47/23 applied in corpus/; no official consolidated text). Formalized in MH-2453.

The law: 'Ko u vršenju službene dužnosti u … bilo kojem organu koji se u cijelosti ili djelimično finansira iz javnih sredstava na nivou Bosne i Hercegovine, učini nešto što inače ne bi smio učiniti ili propusti da učini nešto što bi inače bio
dužan učiniti, kad ne bi bilo novca … ili druge materijalne ili nematerijalne koristi … za sebe ili za drugoga, … bez obzira kada je takav neprikladan poticaj zaprimljen ili obećan, kaznit će se kaznom zatvora od jedne do deset godina i
novčanom kaznom.' (čl. 219b st. 5, inserted by 31/23). 'Službena ili odgovorna osoba u institucijama Bosne i Hercegovine, koja iskorištavanjem svog službenog položaja ili ovlaštenja, prekoračivši granice svog službenog ovlaštenja ili ne
izvršivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist, drugom nanese kakvu štetu ili teže povrijedi prava drugog …' (čl. 220 st. 1); 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist u iznosu koji
prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora najmanje tri godine.' (st. 3). The twin in the FBiH code is BIH-2260; its modules were read for the shape, the articles for the content.

Modelling choices.
* Is čl. 219b st. 5 special at every amount? Its conditions are not narrower than those of čl. 220 st. 3 (a small bribe), and not even than those of st. 1: a duty broken for a promise that is never kept brings no benefit and need not
  harm anyone (`not_special_to_basic_form`). No clause gives it priority. If it displaced čl. 220 all the same, nothing would collide: `no_collision_if_special_at_every_amount`.
* Is the bribe a benefit obtained by the abuse, or only its price? Čl. 220 st. 1 says 'kakvu korist', whatever its source, and čl. 1 st. 26 calls 'imovinska korist' every economic good 'koje je direktno ili indirektno proisteklo iz krivičnog
  djela'; the witness is paid once the unlawful act is done, as agreed. If a bribe did not count, čl. 220 st. 3 would not reach the witness (`outside_220_if_bribe_is_price`), but the bands would still collide where the
  payer gains over 50.000 KM (`conflict_if_bribe_is_price`).
* One offence described twice (`docs/method/conflicts.md`, "Two penalty bands for one act"): the same official, the same breach of duty, the same money and the same harm to the office. Were they two, nothing would collide: `no_collision_if_two`.
* The fine that čl. 219b adds is left out; the bands of prison collide without it.
* Conduct: the prison sentence for the act, in months. A band is read as in BIH-0096: a permission to impose any sentence within it and a duty to stay within it
  (čl. 48 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). 'Najmanje tri godine' runs to the
  general maximum of 20 years (čl. 42 st. 1). Mitigation (čl. 49, 50) lowers a floor and never lifts a ceiling: every witness sentence is above a ceiling.
-/

namespace BihLaw.Findings.Bih3582

def kzSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- A person breaks a duty of office. Amounts in KM. -/
structure Case where
  /-- They perform official duty in a body financed wholly or partly from public funds at the level of Bosnia and Herzegovina (čl. 219b st. 5). -/
  stateBody : Bool
  /-- They are an official or responsible person in the institutions of Bosnia and Herzegovina and use their position or powers (čl. 220 st. 1). -/
  usesPosition : Bool
  /-- They do what they may not do or omit what they must do. -/
  breach : Bool
  /-- They go beyond the limits of their official powers or do not perform their official duties (čl. 220 st. 1). -/
  exceedsOrOmits : Bool
  /-- They would not have done so but for a benefit received or promised (čl. 219b st. 5). -/
  bought : Bool
  /-- The bribe actually received for the breach. -/
  bribe : Nat
  /-- Any other property gain obtained by the breach, for themselves or another. -/
  otherGain : Nat
  /-- Another is harmed or their right more gravely violated (čl. 220 st. 1). -/
  harmsAnother : Bool
  /-- The court finds particularly mitigating circumstances (čl. 49). -/
  mitigated : Bool

/-- The offence of čl. 220 st. 1. -/
def Abuse (s : Case) : Prop :=
  s.usesPosition = true ∧ s.exceedsOrOmits = true ∧ (0 < s.bribe + s.otherGain ∨ s.harmsAnother = true)

/-- Čl. 219b st. 5, quoted above: the court must stay within one to ten years (with mitigation from three months, čl. 50 st. 1 tač. d; tač. e has 30 days for the same floor, BIH-3559). -/
def boughtBreach : Norm Case Nat :=
  { source := kzSource "čl. 219b st. 5"
    scope := fun s => s.stateBody = true ∧ s.breach = true ∧ s.bought = true
    deontic := .duty fun s m => (if s.mitigated then 3 else 12) ≤ m ∧ m ≤ 120 }

/-- Čl. 220 st. 3 with st. 1, quoted above: the court may impose three to 20 years. -/
def abuse3 : Norm Case Nat :=
  { source := kzSource "čl. 220 st. 1, 3"
    scope := fun s => Abuse s ∧ 50000 < s.bribe + s.otherGain
    deontic := .permission fun _ m => 36 ≤ m ∧ m ≤ 240 }

/-- Witness: an official of a ministry of Bosnia and Herzegovina issues an unlawful licence and, as agreed, is then paid 60.000 KM. -/
def witness : Case :=
  { stateBody := true, usesPosition := true, breach := true, exceedsOrOmits := true, bought := true, bribe := 60000, otherGain := 0, harmsAnother := false, mitigated := false }

/-- The same for 500 KM: čl. 219b st. 5 only, as against čl. 220 st. 3. -/
def smallBribe : Case := { witness with bribe := 500 }

/-- An official who by abuse obtains 60.000 KM, bribed by nobody: čl. 220 only. -/
def nobodyPays : Case := { witness with bought := false, bribe := 0, otherGain := 60000 }

/-- The witness in words: an official of a ministry of Bosnia and Herzegovina issues a licence they may not issue, for 60.000 KM paid once it is issued. They broke their duty for a benefit
(čl. 219b st. 5) and by abuse of position obtained a gain over 50.000 KM (čl. 220 st. 3). Twelve years are allowed by the second and above the ceiling of the first.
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

/-- Čl. 219b st. 5 as the court's choice within its band. -/
def boughtBreachChoice : Norm Case Nat :=
  { boughtBreach with deontic := .permission fun _ m => 12 ≤ m ∧ m ≤ 120 }

/-- Čl. 220 st. 3 as a bound; with mitigation the floor is one year (čl. 50 st. 1 tač. b). -/
def abuse3Bound : Norm Case Nat :=
  { abuse3 with deontic := .duty fun s m => (if s.mitigated then 12 else 36) ≤ m ∧ m ≤ 240 }

/-- Without mitigating circumstances two years are allowed by čl. 219b st. 5 and below the floor of čl. 220 st. 3. -/
theorem conflict_lower : GenuineConflict boughtBreachChoice abuse3Bound :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩,
      24, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := smallBribe) ⟨rfl, rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of (t := nobodyPays) ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩ (fun h => Bool.noConfusion h.2.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other readings -/

/-- Čl. 219b st. 5 is not even narrower than the basic form of čl. 220: a duty broken for a promise that is never kept. -/
theorem not_special_to_basic_form : ∃ s, boughtBreach.scope s ∧ ¬ Abuse s :=
  ⟨{ witness with bribe := 0 }, ⟨rfl, rfl, rfl⟩,
    fun h => h.2.2.elim (fun h => absurd h (by decide)) (fun h => Bool.noConfusion h)⟩

/-- Added in the cross-check (MH-2537). The same where the bribe was paid: by čl. 219b st. 6 the offence of st. 5 exists 'bez obzira na to jesu li
učinilac … ispunjavali uvjete da djeluju, iz razloga što nisu preuzeli dužnost ili nisu bili nadležni', and such a person has no position or powers to use
in the sense of čl. 220 st. 1. -/
theorem not_special_to_basic_form_when_paid : ∃ s, boughtBreach.scope s ∧ 50000 < s.bribe ∧ ¬ Abuse s :=
  ⟨{ witness with usesPosition := false }, ⟨rfl, rfl, rfl⟩, by decide, fun h => Bool.noConfusion h.1⟩

/-- Čl. 220 st. 3 if čl. 219b st. 5 displaced it whatever the amount. -/
def abuse3IfDisplaced : Norm Case Nat :=
  { abuse3 with exceptions := [{ source := kzSource "čl. 219b st. 5", holds := boughtBreach.scope }] }

theorem no_collision_if_special_at_every_amount (s : Case) : ¬ Collide abuse3IfDisplaced boughtBreach s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- Čl. 220 st. 3 if a bribe were only the price of the abuse and no benefit obtained by it. -/
def abuse3IfBribeIsPrice : Norm Case Nat :=
  { abuse3 with scope := fun s => Abuse s ∧ 50000 < s.otherGain }

theorem outside_220_if_bribe_is_price : ¬ abuse3IfBribeIsPrice.applies witness :=
  fun h => absurd h.1.2 (by decide)

/-- The witness when the licence also brings the company that paid for it 60.000 KM of unlawful gain ('pribavi sebi ili drugom', čl. 220 st. 1). -/
def payerGains : Case := { witness with otherGain := 60000 }

/-- So the finding does not rest on a bribe being a benefit obtained by the abuse: with a gain of the payer the bands collide also when
the bribe is only the price. Such a gain could be a harm that čl. 219b leaves out, which `witness` avoids. -/
theorem conflict_if_bribe_is_price : GenuineConflict abuse3IfBribeIsPrice boughtBreach :=
  ⟨payerGains,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      144, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := nobodyPays) ⟨⟨rfl, rfl, Or.inl (by decide)⟩, by decide⟩ (fun h => Bool.noConfusion h.2.2))
      (not_moreSpecific_of (t := witness) ⟨rfl, rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Were they two offences

Čl. 53 st. 1: 'Ako je počinilac jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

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


end BihLaw.Findings.Bih3582
