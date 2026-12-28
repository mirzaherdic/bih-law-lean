import BihLaw.Defeasible

/-!
# BIH-2201, cross-check (MH-1940): convicted person engaged by an institution of higher education, Tuzlanski kanton

Written from the articles, before the first module was opened.

* Zakon o visokom obrazovanju, Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25, čl. 59 st. 11: 'Lice koje je pravosnažno osuđeno na kaznu zatvora u trajanju dužem od tri mjeseca za neko od krivičnih djela iz stava (3) ovog člana ne može se angažovati po osnovu ugovora o radu ili nekog drugog ugovornog odnosa na istoj ili drugoj visokoškolskoj ustanovi na području Kantona.'
* St. 3 names the offences (`Kind`) and adds 'druga krivična djela za koja se može izreći kazna zatvora veća od pet godina'.

**The federal rule.** KZ FBiH čl. 121 st. 1 gives a convicted person all rights back once the prison sentence has ended, but for a security measure
or a legal consequence of the conviction. A ban on doing certain work or functions, or on acquiring a calling, licence or status, is such a
consequence (čl. 118 st. 2); it lasts ten years at most from the end of the punishment (čl. 119 st. 2: a law may only shorten it). The general part
applies to all offences 'propisanih zakonima u Federaciji' (čl. 14 st. 1), and the cantons' laws are part of that legislation (čl. 2 st. 1).

**When the difference shows.** A conviction is erased by law (čl. 125), and an erased one no longer bars anyone (st. 7). A sentence of up to five years is
erased within ten years at the latest unless something stops it, so the witness has one of over five years (erased after fifteen).

**Order.** A canton's law and a federal law are of two legal orders, so neither *specialis* nor *posterior* reaches across, and neither act has a clause
that gives way: nothing settles the pair.

**Weak point.** The cantonal article does not say 'forever'. If its silence were filled with the ten years of čl. 119 st. 2, nothing would collide
(`no_conflict_if_capped`). Its words bar whoever 'has been convicted', with no end and no reference to the criminal code.
-/

namespace BihLaw.Findings.Bih2201CrossCheck

/-- What the court imposed (KZ FBiH čl. 6, 41, 59). Prison in completed months. -/
inductive Sanction where
  | prison (months : Nat)
  | longTermPrison
  | fine
  | suspended
  | admonition
  | absolvedOfPunishment
  deriving DecidableEq

/-- The offences of st. 3, to which st. 11 refers. -/
inductive Kind where
  /-- Bribery, and offences against official and other responsible duty. -/
  | briberyOrOfficialDuty
  | sexualFreedomAndMorals
  | incitingHatred
  | infanticide
  | graveBodilyInjury
  | cohabitationWithYoungerMinor
  | takingAwayChild
  | neglectOrAbuseOfChild
  | abandoningChild
  | domesticViolence
  | drugs
  | forgery
  /-- Any other offence. -/
  | other
  deriving DecidableEq

structure Offence where
  kind : Kind
  /-- The longest prison sentence the law allows for it, in years. -/
  maxYears : Nat

/-- St. 3: a named offence, or another 'za koja se može izreći kazna zatvora veća od pet godina'. -/
def Offence.Listed (o : Offence) : Prop := o.kind ≠ .other ∨ 5 < o.maxYears

/-- A final conviction and what followed it. -/
structure Conviction where
  offence : Offence
  /-- The offence is prescribed by a law in the Federation (KZ FBiH čl. 14 st. 1), not only by the state's or another code. -/
  federationLaw : Bool
  sanction : Sanction
  /-- Completed months since the punishment was served, forgiven or lapsed (for a suspended sentence since the end of the probation, for an
  absolved offender since the judgment became final); `none` while that has not happened. -/
  since : Option Nat
  /-- Something stops the erasure: a new offence, running proceedings, a security measure, an unfinished confiscation, or an offence whose conviction
  is never erased (čl. 125 st. 1, 4, 5, 6). -/
  erasureStopped : Bool
  /-- The court ordered the erasure of a sentence of over ten years (čl. 125 st. 2). -/
  erasedByCourt : Bool
  /-- A security measure forbids the person this very activity (čl. 121 st. 1). -/
  securityMeasure : Bool
  /-- A court, an amnesty or a pardon ended the legal consequence early (čl. 120 st. 2, 122 st. 1, 123 st. 1). -/
  consequenceEnded : Bool

/-- At least `n` months have passed since the punishment ended. -/
def Conviction.passed (c : Conviction) (n : Nat) : Prop := ∃ t, c.since = some t ∧ n ≤ t

/-- Čl. 125 st. 1 to 6: the conviction is erased (st. 7: the person counts as not convicted). -/
def Conviction.erased (c : Conviction) : Prop :=
  c.erasureStopped = false ∧
    match c.sanction with
    | .absolvedOfPunishment => c.passed 12
    | .suspended => c.passed 12
    | .fine => c.passed 36
    | .admonition => False
    | .longTermPrison => False
    | .prison m =>
      (m ≤ 12 ∧ c.passed 36) ∨ (12 < m ∧ m ≤ 36 ∧ c.passed 60) ∨ (36 < m ∧ m ≤ 60 ∧ c.passed 120) ∨
        (60 < m ∧ m ≤ 120 ∧ c.passed 180) ∨ (120 < m ∧ c.erasedByCourt = true ∧ c.passed 240)

/-- Prison or long-term prison, as punishment. -/
def Sanction.IsPrison : Sanction → Prop
  | .prison _ => True
  | .longTermPrison => True
  | _ => False

/-- A sentence of prison of more than three months. -/
def Sanction.OverThreeMonths : Sanction → Prop
  | .prison m => 3 < m
  | .longTermPrison => True
  | _ => False

/-- An institution of higher education considers engaging a convicted person. -/
structure Case where
  conviction : Conviction
  /-- The institution is in the canton. -/
  inCanton : Bool
  /-- The person worked at an institution of higher education before ('na istoj ili drugoj'). The bar's words 'Lice koje' do not ask for it; the
  witness meets it, so nothing depends on the reading. -/
  workedThere : Bool

/-- What the person does: takes up the engagement, under an employment or another contract, or does not. -/
inductive Conduct where
  | takes
  | staysOut
  deriving DecidableEq

def kz (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := art }

def cantonal : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Tuzlanskog kantona 21/21 – prečišćeni tekst, 22/21 – autentično tumačenje, 5/22, 11/22, 16/22, 5/25, 14/25", article := "čl. 59 st. 11" }

/-- KZ FBiH čl. 121 st. 1: 'Poslije izdržane, oproštene ili zastarjele kazne zatvora ili kazne dugotrajnog zatvora, osuđene osobe uživaju sva prava
utvrđena ustavom, zakonom i drugim propisima i mogu sticati sva prava, osim onih koja su im ograničena sigurnosnom mjerom ili nastupanjem pravne
posljedice osude.' Conditions: prison or long-term prison, ended; an offence under a law in the Federation (čl. 14 st. 1).
Exceptions: a security measure; a legal consequence that still runs, which čl. 119 st. 2 lets last 'najduže deset godina od dana izdržane, oproštene ili
zastarjele kazne'. Content: as far as the conviction goes, the person may take the position. -/
def rehabilitation : Norm Case Conduct :=
  { source := kz "čl. 121 st. 1; čl. 119 st. 2"
    enacted := 20030801
    scope := fun s => s.conviction.federationLaw = true ∧ s.conviction.sanction.IsPrison ∧ s.conviction.passed 0
    exceptions :=
      [ { source := kz "čl. 121 st. 1", holds := fun s => s.conviction.securityMeasure = true },
        { source := kz "čl. 121 st. 1; čl. 119 st. 2"
          holds := fun s => ¬ s.conviction.passed 120 ∧ s.conviction.consequenceEnded = false } ]
    deontic := .permission fun _ c => c = .takes }

/-- KZ FBiH čl. 125 st. 7: after erasure 'počinitelj krivičnog djela smatra se neosuđivanim', so no bar for the convicted reaches the person. -/
def erasure : Exception Case :=
  { source := kz "čl. 125 st. 7", holds := fun s => s.conviction.erased }

/-- Zakon o visokom obrazovanju čl. 59 st. 11, quoted above. Conditions: a final conviction, to prison of more than three months, for an offence of st. 3; an institution
of the canton. It names no time and no court or code. Exception: erasure. Content: no engagement under any contract. -/
def bar : Norm Case Conduct :=
  { source := cantonal
    scope := fun s => s.inCanton = true ∧ s.conviction.offence.Listed ∧ s.conviction.sanction.OverThreeMonths
    exceptions := [erasure]
    deontic := .duty fun _ c => c ≠ .takes }

/-- A former teacher sentenced to six years for taking a bribe (KZ FBiH čl. 380 st. 1: one to ten years), eleven years after serving it. -/
def witness : Case :=
  { conviction :=
      { offence := { kind := .briberyOrOfficialDuty, maxYears := 10 }, federationLaw := true, sanction := .prison 72, since := some 132
        erasureStopped := false, erasedByCourt := false, securityMeasure := false, consequenceEnded := false }
    inCanton := true, workedThere := true }

theorem witness_not_erased : ¬ witness.conviction.erased := by
  simp [witness, Conviction.erased, Conviction.passed]

theorem rehabilitated : rehabilitation.applies witness := by
  refine ⟨⟨rfl, trivial, ⟨_, rfl, by decide⟩⟩, ?_⟩
  intro e he
  simp only [rehabilitation, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [witness]
  · intro ⟨h, _⟩
    exact h ⟨_, rfl, by decide⟩

/-- **BIH-2201.** The former teacher of the witness: the ten years are over, no measure runs, so čl. 121 st. 1 lets them acquire every right, this work
included; the conviction is not erased (six years: after fifteen), so the canton's law still forbids the engagement. -/
theorem conflict : GenuineConflict rehabilitation bar := by
  refine ⟨witness, ⟨rehabilitated, ⟨⟨rfl, Or.inl (by decide), by simp [witness, Sanction.OverThreeMonths]⟩, ?_⟩, .takes, rfl, by simp⟩, ?_⟩
  · intro e he
    simp only [bar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact witness_not_erased
  · exact unsettled_of_order_ne (by simp [rehabilitation, bar, kz, cantonal]) (fun h => h) (fun h => h)

/-- Control: within ten years of the end of the punishment, if nothing ended the consequence early, nothing collides. -/
theorem no_collision_within_ten_years (s : Case) (h : ¬ s.conviction.passed 120)
    (he : s.conviction.consequenceEnded = false) : ¬ GenuineConflictAt rehabilitation bar s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h, he⟩)

/-- Control: once the conviction is erased nothing collides. -/
theorem no_collision_after_erasure (s : Case) (h : s.conviction.erased) :
    ¬ GenuineConflictAt rehabilitation bar s :=
  not_genuine_of_defeated (Or.inr ⟨erasure, List.mem_cons_self .., h⟩)

/-- Control, the reading not taken: the cantonal article is silent on time, and čl. 119 st. 2 is written into it as an end after ten years. -/
def cappedBar : Norm Case Conduct :=
  { bar with exceptions := [erasure,
      { source := kz "čl. 119 st. 2"
        holds := fun s => s.conviction.passed 120 ∨ s.conviction.consequenceEnded = true }] }

/-- On that reading there is no conflict: the finding rests on the cantonal article meaning what it says, a bar without an end. -/
theorem no_conflict_if_capped : ¬ GenuineConflict rehabilitation cappedBar := by
  intro ⟨s, ⟨⟨_, ha⟩, ⟨_, hb⟩, _⟩, _⟩
  have h1 := ha _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))
  have h2 := hb _ (List.mem_cons_of_mem _ (List.mem_cons_self ..))
  have hp : ¬ s.conviction.passed 120 := fun h => h2 (Or.inl h)
  have he : s.conviction.consequenceEnded = false := by
    cases h : s.conviction.consequenceEnded with
    | false => rfl
    | true => exact absurd (Or.inr h) h2
  exact h1 ⟨hp, he⟩

end BihLaw.Findings.Bih2201CrossCheck
