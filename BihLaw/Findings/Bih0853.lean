import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0853: annual leave of a Kanton Sarajevo police officer with exactly five years of service: 21 working days ('od tri do pet godina') vs 22 ('od pet do sedam godina') (Zakon o policijskim službenicima Kantona Sarajevo čl. 97 st. 2 tač. b, c)

Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, with 26/19, 39/20 and 18/26
applied in `corpus/`; no official consolidation; no amending law touches čl. 97). Formalized in MH-824, on the readings
of BIH-0804 (Zapadnohercegovački) and its counterparts in other cantons.

The texts.
* Čl. 97 st. 1: 'Policijski službenici imaju pravo na najmanje 20, a najviše 30 radnih dana plaćenog godišnjeg odmora,
  zavisno od dužine radnog staža.'
* Čl. 97 st. 2: 'Dužina trajanja godišnjeg odmora iz stava (1) ovog člana, utvrđuje se kako slijedi:' 'a) za radni staž
  od šest mjeseci do tri godine - 20 radnih dana, b) za radni staž od tri do pet godina - 21 radni dan, c) za radni staž
  od pet do sedam godina - 22 radna dana, d) … od sedam do 10 godina - 23 …, e) … od 10 do 12 godina - 24 …, f) … od 12
  do 15 godina - 25 …, g) … od 15 do 20 godina - 27 …, h) … od 20 do 25 godina - 29 … i i) za radni staž preko 25 godina
  - 30 radnih dana.'

Readings the proof rests on.
* Endpoints: 'od x do y' includes both x and y (the ordinary meaning, as in BIH-0270). The list itself supports it for
  'do': its last item is 'preko 25 godina', above 25, so an officer with exactly 25 years has an item only if 'od 20 do
  25 godina' includes 25. Read 'do pet godina' as below five years and the collision disappears (`apart_if_exclusive`);
  that is the finding's first doubt.
* An item fixes the whole leave ('Dužina trajanja … utvrđuje se kako slijedi'), not a minimum or an increase, and an
  officer has one leave for the year: 21 and 22 cannot both be given.

What does not decide it.
* One act and one paragraph: no *lex posterior*. The items cross (four years: tač. b only; six: tač. c only).
* The law has no most-favourable-right clause such as the one that settled BIH-0392 (USK law čl. 97 st. 2). Its čl. 93
  applies the FBiH Zakon o radu, other laws, bylaws and collective agreements 'ukoliko nije drugačije određeno ovim
  zakonom'; čl. 19 st. 3 of the Zakon o radu chooses between that law, a collective agreement, a work rulebook and an
  employment contract, not between two items of another law.
* The collective agreement for the canton's police (Službene novine Kantona Sarajevo 13/26, applied from 1. 1. 2026 to
  31. 12. 2027, čl. 81) does have such a clause, čl. 3 st. 3: 'Ako je neko pravo iz radnog odnosa različito uređeno
  odredbama važećeg Zakona o radu ili drugim propisima koji definišu radnopravne odnose, ovim ili drugim kolektivnim
  ugovorom, ugovorom o radu ili drugim pojedinačnim aktima, za uposlenike se primjenjuje najpovoljnije pravo.' It is not
  encoded as a `yields` of tač. b: it stands in an act below the law ('u skladu sa zakonom i drugim propisima', Zakon o
  radu čl. 141 st. 1) that the law admits only where it does not provide otherwise (čl. 93), so the law's own text does
  not give way. `settled_if_agreement_reaches` shows the other reading, the finding's second doubt: if the clause
  reaches two items of the law, tač. c prevails with 22 days. The agreement's own rule on leave (čl. 14 st. 1, at least
  20 working days) is met by both items.

Modelling choices.
* Situation: a police officer of the Uprava policije (čl. 2 st. 1) by length of service when the leave is fixed (čl. 97
  st. 5), in whole months, so that tač. a, which begins at six months, can be written too. The witness has exactly five
  years, not a day more.
* Conduct: the working days of leave fixed for the year (`Qty .workingDay`).
-/

namespace BihLaw.Findings.Bih0853

open BihLaw BihLaw.Patterns

/-- A police officer of the canton's Uprava policije whose annual leave is being fixed. -/
structure Officer where
  /-- Length of service ('radni staž') when the leave is fixed. -/
  service : Qty .month
  deriving Repr

/-- `n` years, in months. -/
def years (n : Nat) : Qty .month := ⟨12 * n⟩

def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26",
    article }

/-- An item 'za radni staž od … do …' of čl. 97 st. 2, both ends included, and the working days of leave it fixes. -/
def row (name : String) (lo hi : Qty .month) (days : Nat) : ClassRule Officer .month .workingDay :=
  { source := src ("čl. 97 st. 2 " ++ name)
    measure := Officer.service
    band := { lower := .atLeast lo, upper := .atMost hi }
    outcome := workingDays days }

/-- Čl. 97 st. 2 tač. b: "Dužina trajanja godišnjeg odmora iz stava (1) ovog člana, utvrđuje se kako slijedi: … za radni
staž od tri do pet godina - 21 radni dan".

Conditions encoded: from three to five years of service, both included. Compliant: 21 working days. -/
def threeToFive : ClassRule Officer .month .workingDay := row "tač. b" (years 3) (years 5) 21

/-- Čl. 97 st. 2 tač. c: "Dužina trajanja godišnjeg odmora iz stava (1) ovog člana, utvrđuje se kako slijedi: … za radni
staž od pet do sedam godina - 22 radna dana".

Conditions encoded: from five to seven years of service, both included. Compliant: 22 working days. -/
def fiveToSeven : ClassRule Officer .month .workingDay := row "tač. c" (years 5) (years 7) 22

/-- Witness: an officer with exactly five years of service. -/
def witness : Officer := { service := years 5 }

/-- Two items that share an end and fix different days collide there. -/
theorem collide_at_shared_end (p₁ p₂ : String) {x y z : Qty .month} {m n : Nat} (hxy : x ≤ y) (hyz : y ≤ z)
    (hne : m ≠ n) : Collide (row p₁ x y m).toNorm (row p₂ y z n).toNorm { service := y } :=
  ClassRule.collide
    (ClassRule.applies_of trivial ⟨hxy, Nat.le_refl _⟩ (fun _ he => nomatch he))
    (ClassRule.applies_of trivial ⟨Nat.le_refl _, hyz⟩ (fun _ he => nomatch he))
    (fun h => hne (congrArg Qty.val h))

theorem collide : Collide threeToFive.toNorm fiveToSeven.toNorm witness :=
  collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- The witness in words: an officer has exactly five years of service when the leave for the year is fixed. Five years
are 'od tri do pet godina', 21 working days, and 'od pet do sedam godina', 22. One leave is fixed and no number is both.
One paragraph, neither item narrower than the other (four years are in the first only, six in the second only), no clause
of the law on priority: the collision is genuine. -/
theorem conflict : GenuineConflict threeToFive.toNorm fiveToSeven.toNorm :=
  genuine_of_one_act collide rfl (t₁ := { service := years 4 }) (t₂ := { service := years 6 })
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide))
    ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.2 (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The two items meet at five years only. -/
theorem overlap_only_at_five (s : Officer) (ha : threeToFive.toNorm.scope s) (hb : fiveToSeven.toNorm.scope s) :
    s.service = years 5 := by
  have h₁ : s.service.val ≤ 12 * 5 := ha.2.2
  have h₂ : 12 * 5 ≤ s.service.val := hb.2.1
  rw [Qty.ext_iff']
  show s.service.val = 12 * 5
  omega

/-- The same at every other shared end of the list: 3, 7, 10, 12, 15 and 20 years. -/
theorem other_shared_ends :
    Collide (row "tač. a" ⟨6⟩ (years 3) 20).toNorm (row "tač. b" (years 3) (years 5) 21).toNorm
      ⟨years 3⟩ ∧
    Collide (row "tač. c" (years 5) (years 7) 22).toNorm (row "tač. d" (years 7) (years 10) 23).toNorm
      ⟨years 7⟩ ∧
    Collide (row "tač. d" (years 7) (years 10) 23).toNorm
      (row "tač. e" (years 10) (years 12) 24).toNorm ⟨years 10⟩ ∧
    Collide (row "tač. e" (years 10) (years 12) 24).toNorm
      (row "tač. f" (years 12) (years 15) 25).toNorm ⟨years 12⟩ ∧
    Collide (row "tač. f" (years 12) (years 15) 25).toNorm
      (row "tač. g" (years 15) (years 20) 27).toNorm ⟨years 15⟩ ∧
    Collide (row "tač. g" (years 15) (years 20) 27).toNorm
      (row "tač. h" (years 20) (years 25) 29).toNorm ⟨years 20⟩ := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩ <;>
    exact collide_at_shared_end _ _ (by decide) (by decide) (by decide)

/-- Control, the other reading: with 'do pet godina' read as below five years the items never meet. -/
theorem apart_if_exclusive : Band.Disjoint (⟨.atLeast (years 3), .below (years 5)⟩ : Band .month)
    ⟨.atLeast (years 5), .atMost (years 7)⟩ :=
  Band.halfOpen_disjoint _ _ _

/-- Tač. b as it would read if the most-favourable-right clause of the police collective agreement (13/26 čl. 3 st. 3)
reached two items of the law: it gives way to tač. c, the longer leave. The method takes `yields` from the norm's own
act; this is the doubt, not the reading taken. -/
def threeToFiveYielding : Norm Officer (Qty .workingDay) :=
  { threeToFive.toNorm with yields := fun src' => src' = fiveToSeven.toNorm.source }

/-- The second doubt, made exact: on that reading tač. c prevails by an express clause and the pair is settled. -/
theorem settled_if_agreement_reaches : Settled fiveToSeven.toNorm threeToFiveYielding := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact not_moreSpecific_of (a := threeToFiveYielding) (b := fiveToSeven.toNorm) (t := { service := years 4 })
      ⟨trivial, by decide, by decide⟩ (fun h => absurd h.2.1 (by decide)) hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨_, hc, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · cases hc
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih0853
