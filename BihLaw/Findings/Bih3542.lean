import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3542: putting a virus into another's computer that destroys data worth 20 000 KM: a fine or up to two years (čl. 409 st. 2) vs six months to three years (čl. 407 st. 2)

Krivični zakonik Republike Srpske (64/17 to 78/26; the text composed in corpus/ from the gazettes, no official consolidated text). Formalized in MH-2467.

The law: 'Ko unese računarski virus u tuđi kompjuter ili kompjutersku mrežu i time prouzrokuje štetu, kazniće se novčanom kaznom ili kaznom zatvora do dvije godine.' (čl. 409 st. 2).
'Ko neovlašteno izbriše, izmijeni, ošteti, prikrije ili na drugi način učini neupotrebljivim kompjuterski podatak ili program …' (čl. 407 st. 1: a fine or up to one year); 'Ako je
djelom iz stava 1. ovog člana prouzrokovana šteta u iznosu koji prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od šest mjeseci do tri godine.' (st. 2); over 50.000 KM one to five years (st. 3).

Modelling choices.
* St. 2 of čl. 407 grades 'djelo iz stava 1', so the whole of čl. 407 is compared, not the amount alone: were every case of čl. 409 st. 2 a case of čl. 407 st. 1, čl. 409 would displace
  čl. 407 at every amount (`settled_if_virus_always_harms_data`, as in BIH-2255). It is not: a virus that chokes a network, uses up another's computing power or copies secrets out
  causes damage and leaves every data item and program as it was. And data are erased by hand without a virus. The conditions cross also when st. 1 is compared (`article407_not_wider`).
* St. 3 of čl. 407 takes the damage over 50 000 KM out of st. 2: an exception.
* Graver consequence (čl. 34; added in the cross-check, MH-2550): the penalty of st. 2 may be imposed 'ako je u odnosu na tu posljedicu učinilac postupao nehatno, a izuzetno i
  umišljajno ako time nisu ostvarena obilježja nekog drugog krivičnog djela'. Damage by a virus is a feature of čl. 409 st. 2, so an intended damage of that amount may fall outside
  st. 2: an exception. The witness was careless of the amount.
* One offence: the same person and act, the same data, and one damage, which both articles name ('štetu', 'šteta'). Both stand in one chapter.
* Computer sabotage (čl. 408) needs the aim to stop processing that matters to a public body or another subject: the witness has no such aim. Written as an exception of both.
* Mitigation (čl. 53, 54) lowers floors only; the sentence of the witness is above a ceiling.
* Conduct: the punishment determined for the act. A band is read as a permission for the court to choose within it and a duty to stay within it (čl. 52 st. 1:
  'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* One offence described twice, or two (čl. 56 st. 1)? The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Were they two,
  each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two, and neither article names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3542

/-- Conduct: the main punishment determined for the act (one only, čl. 44 st. 4). -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- A person interferes with another's computer or its data, with intent. The damage in KM. -/
structure Case where
  /-- 'unese računarski virus u tuđi kompjuter ili kompjutersku mrežu' (čl. 409 st. 2). -/
  putsVirusIn : Bool
  /-- 'neovlašteno' (čl. 407 st. 1). -/
  unauthorised : Bool
  /-- 'izbriše, izmijeni, ošteti, prikrije ili na drugi način učini neupotrebljivim kompjuterski podatak ili program' (čl. 407 st. 1). -/
  harmsDataOrProgram : Bool
  /-- The damage caused by it. -/
  damage : Nat
  /-- 'sa namjerom da onemogući ili znatno ometa postupak elektronske obrade i prenosa podataka koji su od značaja za …' (čl. 408). -/
  sabotageAim : Bool
  /-- The damage over 10 000 KM was itself intended and has the features of another offence (čl. 34, last clause). -/
  amountIntendedOtherOffence : Bool
  deriving DecidableEq, Repr

/-- Čl. 408, computer sabotage: six months to five years. -/
def sabotage : Exception Case := { source := kzSource "čl. 408", holds := fun s => s.sabotageAim = true }

/-- Čl. 407 st. 3: 'šteta u iznosu koji prelazi 50.000 KM'. -/
def over50 : Exception Case := { source := kzSource "čl. 407 st. 3", holds := fun s => 50000 < s.damage }

/-- Čl. 34: no graver penalty for an intended graver consequence that has the features of another offence. -/
def intendedAmount : Exception Case := { source := kzSource "čl. 34", holds := fun s => s.amountIntendedOtherOffence = true }

/-- The offence of čl. 407 st. 1. -/
def DataHarm (s : Case) : Prop := s.unauthorised = true ∧ s.harmsDataOrProgram = true

/-- The conditions of čl. 409 st. 2. -/
def VirusDamage (s : Case) : Prop := s.putsVirusIn = true ∧ 0 < s.damage

/-- Čl. 407 st. 2 with st. 1, quoted above. The court may impose six months to three years. -/
def data407 : Norm Case Punishment :=
  { source := kzSource "čl. 407 st. 2, st. 1"
    scope := fun s => DataHarm s ∧ 10000 < s.damage
    exceptions := [over50, sabotage, intendedAmount]
    deontic := .permission fun _ p => prisonFromTo 6 36 p }

/-- Čl. 409 st. 2, quoted above. The court must stay with a fine or up to two years. -/
def virus409 : Norm Case Punishment :=
  { source := kzSource "čl. 409 st. 2"
    scope := VirusDamage
    exceptions := [sabotage]
    deontic := .duty fun _ p => fineOrPrisonTo 24 p }

/-- Witness: a person sends a virus into a firm's computer; it erases the firm's data, a damage of 20 000 KM, an amount he carelessly did
not think of. No aim to stop the firm's processing. -/
def witness : Case :=
  { putsVirusIn := true, unauthorised := true, harmsDataOrProgram := true, damage := 20000,
    sabotageAim := false, amountIntendedOtherOffence := false }

/-- A virus chokes a network and leaves the data whole: čl. 409 only. -/
def chokedNetwork : Case := { witness with harmsDataOrProgram := false }

/-- A dismissed clerk erases the files by hand: čl. 407 only. -/
def byHand : Case := { witness with putsVirusIn := false }

theorem collide : Collide data407 virus409 witness := by
  refine ⟨⟨⟨⟨rfl, rfl⟩, by decide⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩, .prison 30, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩
  · simp [data407, over50, sabotage, intendedAmount, witness]
  · simp [virus409, sabotage, witness]

/-- The witness in words: a person sends a virus into a firm's computer, and it erases data worth 20 000 KM. The virus is put into another's computer and causes damage (čl. 409 st. 2);
data are erased without authority with a damage over 10 000 KM (čl. 407 st. 2). Two and a half years are allowed by čl. 407 st. 2 and above the ceiling of čl. 409 st. 2. -/
theorem conflict : GenuineConflict data407 virus409 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := byHand) ⟨⟨rfl, rfl⟩, by decide⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := chokedNetwork) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1.2))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A fine goes the other way: čl. 409 st. 2 allows it, čl. 407 st. 2 has prison only. -/
theorem fine_only_409 : fineOrPrisonTo 24 .fine ∧ ¬ prisonFromTo 6 36 .fine := ⟨trivial, fun h => h⟩

/-! ## Čl. 407 compared whole -/

/-- The whole of čl. 407, its band set by the damage. -/
def article407 : Norm Case Punishment :=
  { source := kzSource "čl. 407 st. 1, 2, 3"
    scope := DataHarm
    exceptions := [sabotage]
    deontic := .permission fun s p =>
      if 50000 < s.damage then prisonFromTo 12 60 p else if 10000 < s.damage then prisonFromTo 6 36 p else fineOrPrisonTo 12 p }

/-- Čl. 409 st. 2 is not narrower than čl. 407 as a whole: the choked network. -/
theorem article407_not_wider : ¬ MoreSpecific virus409 article407 :=
  not_moreSpecific_of (t := chokedNetwork) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.2)

/-- Čl. 409 st. 2 cut down to viruses that harm data or a program. -/
def virusHarmingData : Norm Case Punishment :=
  { virus409 with scope := fun s => VirusDamage s ∧ DataHarm s }

/-- Not taken: were every damage by a virus harm to data or a program, čl. 409 st. 2 would be the special offence and displace the whole of čl. 407. -/
theorem settled_if_virus_always_harms_data : Settled virusHarmingData article407 :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, byHand, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za
svako od tih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `data407`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `data407`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := data407.source
    scope := data407.scope
    exceptions := data407.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 36 f.punishment }

/-- `virus409`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := virus409.source
    scope := virus409.scope
    exceptions := virus409.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 24 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3542
