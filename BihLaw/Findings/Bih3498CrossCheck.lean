import BihLaw.Defeasible

/-!
# BIH-3498, second formalization (MH-2555)

Written from the claim and the articles alone. The law on the peaceful settlement of labour disputes (91/16, in force since 5 November 2016) čl. 41 st. 1 tač. 3: only a
person not sentenced to unconditional prison of more than six months may be appointed arbitrator or conciliator.
The RS Krivični zakonik (64/17, in force since 18 July 2017) limits what a conviction may bring: no legal consequence after a fine, a
suspended sentence or a release from punishment (čl. 86 st. 2); a ban on acquiring a right, which includes a ban on a function in a body of
Republika Srpska, a company or another legal person (čl. 87 st. 2 tač. 1), for at most five years after the punishment, unless a law sets a
shorter time (čl. 88 st. 2); otherwise the person enjoys all rights (čl. 89 st. 4).

The norms collide. **Whether a rule of priority settles the collision depends on what is compared**, and the texts do not say:

* `conflict`: the code's articles are one rule on every bar from a conviction, with its limits as content. Of the bar only convictions for
  offences of the laws of Republika Srpska are compared, the ones the general part speaks of (čl. 16). Then the bar is the narrower and the
  earlier rule, *specialis* and *posterior* point opposite ways, and nothing settles the pair.
* `settled_if_compared_whole`: the bar as written. It also reaches convictions under the codes of the Federation, of BiH, of Brčko or of
  another state. The conditions then cross and the later code prevails.
  `settled_if_limits_are_conditions` gives the same where the limits are read as conditions of the permission.
* `no_conflict_if_condition_of_office`: the clean record read as a requirement of the office and no "pravna posljedica osude".

After five years the conviction may still stand: prison of more than three and up to five years is erased only after ten (čl. 90 st. 2
tač. 5). An erased conviction leaves the person "neosuđivan" (čl. 89 st. 1), outside the bar.
The bar follows only unconditional prison, so čl. 86 st. 2 never meets it: the collision is with the five years of čl. 88 st. 2 alone.
-/

namespace BihLaw.Findings.Bih3498CrossCheck

inductive Sentence where
  | prison
  | fine
  | suspended
  | released
  deriving Repr, DecidableEq

/-- A person with a past before the criminal courts, and a right they want to acquire. -/
structure Situation where
  /-- The right is this function: arbitrator or conciliator, appointed by the Economic and Social Council (čl. 43). -/
  forOffice : Bool
  /-- The other conditions of the function are met. -/
  otherwiseEligible : Bool
  /-- Convicted by a final judgment. -/
  convicted : Bool
  /-- The conviction has been erased (čl. 89 st. 1, 90, 91). -/
  erased : Bool
  /-- The offence is laid down in a law of Republika Srpska (čl. 16, 123 st. 1 tač. 2). -/
  offenceOfRsLaw : Bool
  sentence : Sentence
  /-- Its length in months. -/
  months : Nat
  /-- The prison sentence has been served, remitted or is time-barred. -/
  punishmentOver : Bool
  /-- Full years since then. -/
  yearsSince : Nat
  /-- A security measure restricts the right (čl. 89 st. 4). -/
  securityMeasure : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | appoint
  | refuse
  deriving Repr, DecidableEq

def special : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova", gazette := "Službeni glasnik Republike Srpske 91/16"
    article := "čl. 41 st. 1 tač. 3" }

def code : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := "čl. 86 st. 2; čl. 87 st. 2 tač. 1; čl. 88 st. 2; čl. 89 st. 4" }

/-- No bar from the conviction can stand any more. Čl. 86 st. 2: "Pravne posljedice osude ne mogu nastupiti kad je za krivično djelo
učiniocu izrečena novčana kazna, uslovna osuda ili kad je učinilac oslobođen od kazne." Čl. 88 st. 2: "Pravne posljedice osude koje se
sastoje u zabrani sticanja određenih prava traju najduže pet godina od dana izdržane, oproštene ili zastarjele kazne". -/
def BeyondLimits (s : Situation) : Prop :=
  s.sentence ≠ .prison ∨ (s.punishmentOver = true ∧ 5 < s.yearsSince)

/-- Čl. 41 st. 1 as written: "Za arbitra i miritelja može da bude imenovano lice koje ispunjava sljedeće uslove: … 3) da nije osuđivano na
bezuslovnu zatvorsku kaznu u trajanju dužem od šest mjeseci." -/
def bar : Norm Situation Conduct :=
  { source := special, enacted := 20161105
    scope := fun s => s.forOffice = true ∧ s.convicted = true ∧ s.erased = false ∧ s.sentence = .prison ∧ 6 < s.months
    deontic := .duty fun _ c => c = .refuse }

/-- The same bar as to what the code speaks of: a conviction for an offence of the laws of Republika Srpska. -/
def barAfterRsConviction : Norm Situation Conduct :=
  { bar with
    scope := fun s => s.forOffice = true ∧ s.convicted = true ∧ s.erased = false ∧ s.offenceOfRsLaw = true ∧ s.sentence = .prison ∧ 6 < s.months }

/-- The code's rule on every bar from a conviction, its limits as content. Čl. 89 st. 4: "Poslije izdržane, oproštene ili zastarjele kazne
zatvora … osuđena lica i prije rehabilitacije uživaju sva prava utvrđena ustavom, zakonima ili drugim propisima, osim onih koja su im
ograničena usljed izrečene mjere bezbjednosti ili usljed nastupanja pravne posljedice osude." -/
def limits : Norm Situation Conduct :=
  { source := code, enacted := 20170718
    scope := fun s => s.convicted = true ∧ s.offenceOfRsLaw = true
    deontic := .permission fun s c => c = .appoint ∧ s.otherwiseEligible = true ∧ BeyondLimits s ∧ s.securityMeasure = false }

/-- The same rule with the limits as conditions of the permission. -/
def mayAcquire : Norm Situation Conduct :=
  { limits with
    scope := fun s =>
      s.convicted = true ∧ s.offenceOfRsLaw = true ∧ s.otherwiseEligible = true ∧ BeyondLimits s ∧ s.securityMeasure = false
    deontic := .permission fun _ c => c = .appoint }

/-- Sentenced to four years for an offence of the RS code, served seven years ago; no measure. -/
def witness : Situation :=
  { forOffice := true, otherwiseEligible := true, convicted := true, erased := false, offenceOfRsLaw := true
    sentence := .prison, months := 48, punishmentOver := true, yearsSince := 7, securityMeasure := false }

theorem barAfterRsConviction_narrower : MoreSpecific barAfterRsConviction limits :=
  ⟨fun _ h => ⟨h.2.1, h.2.2.2.1⟩, { witness with forOffice := false }, ⟨rfl, rfl⟩, fun h => by cases h.1⟩

theorem unsettled : ¬ Settled limits barAfterRsConviction ∧ ¬ Settled barAfterRsConviction limits :=
  (unsettled_specialis_posterior (a := barAfterRsConviction) (b := limits) ⟨rfl, rfl, barAfterRsConviction_narrower⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩).symm

/-- **BIH-3498**, compared as to convictions under the laws of Republika Srpska: seven years after the sentence was served the code lets the
person of the witness situation acquire the function, and the special law bars them for good. -/
theorem conflict : GenuineConflict limits barAfterRsConviction :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩, .appoint,
    ⟨rfl, rfl, Or.inr ⟨rfl, by decide⟩, rfl⟩, fun h => by cases h⟩, unsettled⟩

/-- The bar as written collides with the code in the same situation. -/
theorem collide_whole : Collide limits bar witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, by decide⟩, .appoint,
    ⟨rfl, rfl, Or.inr ⟨rfl, by decide⟩, rfl⟩, fun h => by cases h⟩

/-- A later norm that the earlier one is not narrower than prevails, if no clause orders the two. -/
theorem settled_of_later {a b : Norm Situation Conduct} (hj : a.source = code) (hb : b.source = special)
    (hea : a.enacted = 20170718) (heb : b.enacted = 20161105) (hs : ¬ MoreSpecific b a)
    (hy : ∀ src, ¬ a.yields src) (ho : ∀ src, ¬ b.overrides src) (hr : ∀ src, ¬ b.outranks src) : Settled a b := by
  refine ⟨⟨.posterior, rfl, ?_, ?_, ?_, ?_, ?_⟩, ?_⟩
  · simp [SameOrder, hj, hb, code, special]
  · simp [SameRank, hj, hb, code, special]
  · simp [hj, hb, code, special]
  · omega
  · omega
  · intro β hp
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => have h := hp.2.2.2.2; omega
    | express => exact hp.elim (hy _) (fun h => ho _ h.1)
    | superior =>
      rcases hp.1 with h | h | h
      · exact absurd h.2 (by rw [hj, hb]; decide)
      · exact absurd h.1 (by rw [hb]; decide)
      · exact hr _ h

/-- The other comparison: the bar whole also reaches a person convicted under the code of the Federation, of BiH or of Brčko, whose offence
is not one of the laws of Republika Srpska (čl. 16). The conditions cross and the later code prevails. -/
theorem settled_if_compared_whole : Settled limits bar :=
  settled_of_later rfl rfl rfl rfl
    (not_moreSpecific_of (t := { witness with offenceOfRsLaw := false }) ⟨rfl, rfl, rfl, rfl, by decide⟩ (fun h => by cases h.2))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With the limits as conditions the bar also covers a person two years after prison, whom the permission does not: they cross again. -/
theorem settled_if_limits_are_conditions : Settled mayAcquire barAfterRsConviction :=
  settled_of_later rfl rfl rfl rfl
    (not_moreSpecific_of (t := { witness with yearsSince := 2 }) ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩
      (fun h => h.2.2.2.1.elim (fun h => h rfl) (fun h => absurd h.2 (by decide))))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: the clean record as a requirement of the office, which the code's limits on "pravne posljedice osude" do not reach. -/
def limitsWithoutRequirementsOfOffice : Norm Situation Conduct :=
  { limits with exceptions := [{ source := special, holds := fun s => s.forOffice = true }] }

theorem no_conflict_if_condition_of_office : ¬ GenuineConflict limitsWithoutRequirementsOfOffice barAfterRsConviction := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.2.1.1.1⟩) hg

end BihLaw.Findings.Bih3498CrossCheck
