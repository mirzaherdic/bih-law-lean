import BihLaw.Defeasible

/-!
# BIH-2205, cross-check (MH-1940): convicted person as rector, dean, director or founder, Unsko-sanski kanton

Written from the articles, before the first module was opened. Zakon o visokom obrazovanju na području Unsko-sanskog kantona, Službeni glasnik
Unsko-sanskog kantona 26/24:

* Čl. 86 st. 5: 'Rektor univerziteta, odnosno direktor visoke škole ne može biti lice koje je pravosnažnom presudom osuđeno za krivično djelo podmićivanja i krivično djelo protiv odgovorne i druge službene dužnosti, kao i za krivična djela protiv spolnog integriteta i krivična djela na štetu djece i maloljetnika.'
* Čl. 88 st. 8: 'Dekan, odnosno direktor instituta ne može biti lice koje …', the same words.
* Čl. 35 st. 6: 'Osnivač visokoškolske ustanove ne može biti fizičko lice koje je pravosnažnom presudom osuđeno na kaznu zatvora za krivična djela učinjena protiv službene dužnosti, protiv spolnog integriteta, seksualnog zlostavljanja i iskorištavanja djeteta, protiv života i tijela, protiv slobode i prava čovjeka i građanina, protiv braka, porodice i mladeži, kao ni lice koje je prekršilo kodeks profesionalne etike u skladu s ovim Zakonom.'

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

**Two collisions.** Čl. 86 and 88 ask for a conviction and no kind of sentence, so they also bar a person who was only fined or had a suspended sentence;
KZ FBiH čl. 117 st. 2 says that no legal consequence can follow then (`conflict_rector_fine`, `conflict_dean_fine`). Čl. 35 asks for a sentence to
prison, so for a founder only the ten years count.

**'Podmićivanja i … protiv … službene dužnosti'** lists kinds of offence; it does not ask for two convictions. The witness took a bribe, which the
code places among both (glava XXXI).
-/

namespace BihLaw.Findings.Bih2205CrossCheck

/-- What the court imposed (KZ FBiH čl. 6, 41, 59). Prison in completed months. -/
inductive Sanction where
  | prison (months : Nat)
  | longTermPrison
  | fine
  | suspended
  | admonition
  | absolvedOfPunishment
  deriving DecidableEq

inductive Offence where
  | bribery
  | officialDuty
  | sexualIntegrity
  /-- Offences to the harm of children and minors, sexual abuse of a child among them. -/
  | againstChildren
  | lifeAndBody
  | freedomAndRights
  | marriageFamilyYouth
  | other
  deriving DecidableEq

/-- The offences of čl. 86 st. 5 and 88 st. 8. -/
def Offence.BarsOffice : Offence → Prop
  | .bribery => True
  | .officialDuty => True
  | .sexualIntegrity => True
  | .againstChildren => True
  | _ => False

/-- The offences of čl. 35 st. 6. Bribery counts through 'protiv službene dužnosti' only if so read, so it is left out here; of the offences against
children the article names sexual abuse and those against marriage, family and youth, so the wider group is left out too. -/
def Offence.BarsFounder : Offence → Prop
  | .officialDuty => True
  | .sexualIntegrity => True
  | .lifeAndBody => True
  | .freedomAndRights => True
  | .marriageFamilyYouth => True
  | _ => False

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

/-- Čl. 117 st. 2: the sanctions after which 'pravne posljedice osude ne mogu nastupiti'. -/
def Sanction.NoConsequences : Sanction → Prop
  | .fine => True
  | .suspended => True
  | .admonition => True
  | .absolvedOfPunishment => True
  | _ => False

inductive Position where
  | rector
  | collegeDirector
  | dean
  | instituteDirector
  | founder
  deriving DecidableEq

/-- A person is to take a position at an institution of higher education of the canton, and meets every other condition for it. -/
structure Case where
  conviction : Conviction
  position : Position
  naturalPerson : Bool

inductive Conduct where
  | takes
  | staysOut
  deriving DecidableEq

def kz (art : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article := art }

def cantonal (art : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona"
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24", article := art }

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

/-- KZ FBiH čl. 117 st. 2: 'Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili
uvjetna osuda ili kad je učinitelj oslobođen kazne.' Since a ban on doing a function is a legal consequence (čl. 118 st. 2 tač. a, b), the conviction leaves
the person free to take it. A security measure is no legal consequence and stays an exception. -/
def noConsequence : Norm Case Conduct :=
  { source := kz "čl. 117 st. 2"
    enacted := 20030801
    scope := fun s => s.conviction.federationLaw = true ∧ s.conviction.sanction.NoConsequences
    exceptions := [{ source := kz "čl. 121 st. 1", holds := fun s => s.conviction.securityMeasure = true }]
    deontic := .permission fun _ c => c = .takes }

/-- čl. 86 st. 5, quoted above. Conditions: rector or director of a college; a final conviction, whatever the sentence, for a listed offence. Exception: erasure. -/
def rectorBar : Norm Case Conduct :=
  { source := cantonal "čl. 86 st. 5"
    scope := fun s => (s.position = .rector ∨ s.position = .collegeDirector) ∧ s.conviction.offence.BarsOffice
    exceptions := [erasure]
    deontic := .duty fun _ c => c ≠ .takes }

/-- čl. 88 st. 8, quoted above. Conditions: dean or director of an institute; a final conviction, whatever the sentence, for a listed offence. Exception: erasure. -/
def deanBar : Norm Case Conduct :=
  { source := cantonal "čl. 88 st. 8"
    scope := fun s => (s.position = .dean ∨ s.position = .instituteDirector) ∧ s.conviction.offence.BarsOffice
    exceptions := [erasure]
    deontic := .duty fun _ c => c ≠ .takes }

/-- čl. 35 st. 6, quoted above. Conditions: a natural person as founder; a final conviction to prison for a listed offence. The ban for breaking the code of ethics is another ground. Exception: erasure. -/
def founderBar : Norm Case Conduct :=
  { source := cantonal "čl. 35 st. 6"
    scope := fun s => (s.position = .founder ∧ s.naturalPerson = true) ∧ s.conviction.offence.BarsFounder ∧ s.conviction.sanction.IsPrison
    exceptions := [erasure]
    deontic := .duty fun _ c => c ≠ .takes }

/-- A professor sentenced to six years for taking a bribe (KZ FBiH čl. 380 st. 1), eleven years after serving it. -/
def rectorWitness : Case :=
  { conviction :=
      { offence := .bribery, federationLaw := true, sanction := .prison 72, since := some 132
        erasureStopped := false, erasedByCourt := false, securityMeasure := false, consequenceEnded := false }
    position := .rector, naturalPerson := true }

theorem rector_witness_not_erased : ¬ rectorWitness.conviction.erased := by
  simp [rectorWitness, Conviction.erased, Conviction.passed]

theorem rector_rehabilitated : rehabilitation.applies rectorWitness := by
  refine ⟨⟨rfl, trivial, ⟨_, rfl, by decide⟩⟩, ?_⟩
  intro e he
  simp only [rehabilitation, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [rectorWitness]
  · intro ⟨h, _⟩
    exact h ⟨_, rfl, by decide⟩

/-- **BIH-2205.** Rector: the ten years are over, so čl. 121 st. 1 lets the professor acquire every right; the conviction is not erased (six years: after
fifteen), so čl. 86 st. 5 still forbids the office. -/
theorem conflict : GenuineConflict rehabilitation rectorBar := by
  refine ⟨rectorWitness, ⟨rector_rehabilitated, ⟨⟨Or.inl rfl, trivial⟩, ?_⟩, .takes, rfl, by simp⟩, ?_⟩
  · intro e he
    simp only [rectorBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact rector_witness_not_erased
  · exact unsettled_of_order_ne (by simp [rehabilitation, rectorBar, kz, cantonal]) (fun h => h) (fun h => h)

/-- The same conviction; the office is that of a dean. -/
def deanWitness : Case :=
  { conviction :=
      { offence := .bribery, federationLaw := true, sanction := .prison 72, since := some 132
        erasureStopped := false, erasedByCourt := false, securityMeasure := false, consequenceEnded := false }
    position := .dean, naturalPerson := true }

theorem dean_witness_not_erased : ¬ deanWitness.conviction.erased := by
  simp [deanWitness, Conviction.erased, Conviction.passed]

theorem dean_rehabilitated : rehabilitation.applies deanWitness := by
  refine ⟨⟨rfl, trivial, ⟨_, rfl, by decide⟩⟩, ?_⟩
  intro e he
  simp only [rehabilitation, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [deanWitness]
  · intro ⟨h, _⟩
    exact h ⟨_, rfl, by decide⟩

/-- Dean: the same against čl. 88 st. 8. -/
theorem conflict_dean : GenuineConflict rehabilitation deanBar := by
  refine ⟨deanWitness, ⟨dean_rehabilitated, ⟨⟨Or.inl rfl, trivial⟩, ?_⟩, .takes, rfl, by simp⟩, ?_⟩
  · intro e he
    simp only [deanBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact dean_witness_not_erased
  · exact unsettled_of_order_ne (by simp [rehabilitation, deanBar, kz, cantonal]) (fun h => h) (fun h => h)

/-- Six years for abuse of office (KZ FBiH čl. 383 st. 2: one to ten years), eleven years after serving them; a college is founded. -/
def founderWitness : Case :=
  { conviction :=
      { offence := .officialDuty, federationLaw := true, sanction := .prison 72, since := some 132
        erasureStopped := false, erasedByCourt := false, securityMeasure := false, consequenceEnded := false }
    position := .founder, naturalPerson := true }

theorem founder_witness_not_erased : ¬ founderWitness.conviction.erased := by
  simp [founderWitness, Conviction.erased, Conviction.passed]

theorem founder_rehabilitated : rehabilitation.applies founderWitness := by
  refine ⟨⟨rfl, trivial, ⟨_, rfl, by decide⟩⟩, ?_⟩
  intro e he
  simp only [rehabilitation, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [founderWitness]
  · intro ⟨h, _⟩
    exact h ⟨_, rfl, by decide⟩

/-- Founder: the same against čl. 35 st. 6. -/
theorem conflict_founder : GenuineConflict rehabilitation founderBar := by
  refine ⟨founderWitness, ⟨founder_rehabilitated, ⟨⟨⟨rfl, rfl⟩, trivial, trivial⟩, ?_⟩, .takes, rfl, by simp⟩, ?_⟩
  · intro e he
    simp only [founderBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact founder_witness_not_erased
  · exact unsettled_of_order_ne (by simp [rehabilitation, founderBar, kz, cantonal]) (fun h => h) (fun h => h)

/-- A professor fined for giving a bribe (KZ FBiH čl. 381 st. 2 allows a fine), a year after paying. -/
def rectorFined : Case :=
  { conviction :=
      { offence := .bribery, federationLaw := true, sanction := .fine, since := some 12
        erasureStopped := false, erasedByCourt := false, securityMeasure := false, consequenceEnded := false }
    position := .rector, naturalPerson := true }

theorem rector_fined_witness_not_erased : ¬ rectorFined.conviction.erased := by
  simp [rectorFined, Conviction.erased, Conviction.passed]

/-- Rector after a fine: no legal consequence can follow (čl. 117 st. 2), but čl. 86 st. 5 bars whoever was convicted (erased only after three years). -/
theorem conflict_rector_fine : GenuineConflict noConsequence rectorBar := by
  refine ⟨rectorFined, ⟨⟨⟨rfl, trivial⟩, ?_⟩, ⟨⟨Or.inl rfl, trivial⟩, ?_⟩, .takes, rfl, by simp⟩, ?_⟩
  · intro e he
    simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [rectorFined]
  · intro e he
    simp only [rectorBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact rector_fined_witness_not_erased
  · exact unsettled_of_order_ne (by simp [noConsequence, rectorBar, kz, cantonal]) (fun h => h) (fun h => h)

/-- The same fine; the office is that of a dean. -/
def deanFined : Case :=
  { conviction :=
      { offence := .bribery, federationLaw := true, sanction := .fine, since := some 12
        erasureStopped := false, erasedByCourt := false, securityMeasure := false, consequenceEnded := false }
    position := .dean, naturalPerson := true }

theorem dean_fined_witness_not_erased : ¬ deanFined.conviction.erased := by
  simp [deanFined, Conviction.erased, Conviction.passed]

/-- Dean after a fine. -/
theorem conflict_dean_fine : GenuineConflict noConsequence deanBar := by
  refine ⟨deanFined, ⟨⟨⟨rfl, trivial⟩, ?_⟩, ⟨⟨Or.inl rfl, trivial⟩, ?_⟩, .takes, rfl, by simp⟩, ?_⟩
  · intro e he
    simp only [noConsequence, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    simp [deanFined]
  · intro e he
    simp only [deanBar, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact dean_fined_witness_not_erased
  · exact unsettled_of_order_ne (by simp [noConsequence, deanBar, kz, cantonal]) (fun h => h) (fun h => h)

/-- Control: čl. 35 st. 6 never meets čl. 117 st. 2, since it asks for a sentence to prison. -/
theorem founder_no_collision_without_prison (s : Case) : ¬ GenuineConflictAt noConsequence founderBar s := by
  intro ⟨⟨⟨⟨_, h⟩, _⟩, ⟨⟨_, _, h'⟩, _⟩, _⟩, _⟩
  revert h h'
  cases s.conviction.sanction <;> simp [Sanction.NoConsequences, Sanction.IsPrison]

/-- Control: within ten years of the end of the punishment, if nothing ended the consequence early, nothing collides. -/
theorem no_collision_within_ten_years (s : Case) (h : ¬ s.conviction.passed 120)
    (he : s.conviction.consequenceEnded = false) : ¬ GenuineConflictAt rehabilitation rectorBar s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_of_mem _ (List.mem_cons_self ..), h, he⟩)

/-- Control: once the conviction is erased nothing collides. -/
theorem no_collision_after_erasure (s : Case) (h : s.conviction.erased) :
    ¬ GenuineConflictAt rehabilitation rectorBar s :=
  not_genuine_of_defeated (Or.inr ⟨erasure, List.mem_cons_self .., h⟩)

/-- Control, the reading not taken: the cantonal article is silent on time, and čl. 119 st. 2 is written into it as an end after ten years. -/
def cappedBar : Norm Case Conduct :=
  { rectorBar with exceptions := [erasure,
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

end BihLaw.Findings.Bih2205CrossCheck
