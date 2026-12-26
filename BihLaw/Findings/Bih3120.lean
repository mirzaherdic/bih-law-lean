import BihLaw.Defeasible

/-!
# BIH-3120: Emigrant who returned to Republika Srpska: right to citizenship only on all the conditions of ordinary naturalisation (Zakon o državljanstvu RS čl. 13 st. 1) vs without the three years of residence and without giving up the earlier citizenship (Zakon o državljanstvu BiH čl. 13 st. 1)

Formalized in MH-2163. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "RL": Zakon o
državljanstvu Republike Srpske (Službeni glasnik Republike Srpske 59/14). "CL": Zakon o državljanstvu Federacije Bosne i Hercegovine (34/16).

* SL čl. 13 st. 1: 'Slijedeća lica imaju pravo da dobiju državljanstvo BiH na osnovu zahtjeva bez ispunjavanja uslova iz člana 9. stav (1), tač. b) i f).
  a) emigranti koji su se vratili u Bosnu i Hercegovinu'. Tač. b: three years of permanent residence; tač. f: giving up the earlier citizenship.
* RL čl. 13 st. 1: 'Lica koja imaju pravo da dobiju državljanstvo Republike Srpske na osnovu zahtjeva uz ispunjavanje uslova iz člana 11. ovog zakona su:
  a) iseljenici koji su se vratili u Republiku Srpsku'. Čl. 14: an emigrant is one 'koje se iselilo iz Republike Srpske ili sa prostora bivše Bosne i
  Hercegovine sa namjerom da se stalno nastani u inostranstvu'.
* RL čl. 11 st. 1 tač. b: 'da ima odobren stalni boravak na teritoriji Republike Srpske najmanje tri godine prije podnošenja zahtjeva'; tač. đ: 'da mu prestane
  ranije državljanstvo …', with its own exceptions.
* RL čl. 40: tač. đ does not concern emigrants (čl. 14) 'kojima je prije stupanja na snagu ovog zakona nepravično oduzeto državljanstvo bivše SFRJ, odnosno bivše
  Kraljevine Jugoslavije', nor two generations of their descendants.

**'Uz ispunjavanje'** (with the conditions of čl. 11 met) is the wording of the gazette. It has a sense of its own: čl. 11 only opens a possibility ('može steći'), čl. 13
gives a right to whoever meets the same conditions. The reading not taken is that 'uz' is a slip for 'bez' (without): then nothing collides
(`no_collision_if_uz_means_bez`), but čl. 40 would free emigrants from a condition they were never under.

**Who is an emigrant under SL?** SL does not define the word. The model asks for the most it can ask: departure from BiH with the intention of settling abroad for good, which are
the words of RL čl. 14 too. So the two laws mean the same person here, unlike BIH-2340.

**SL čl. 14, RL čl. 28** open a way of their own to a person whose citizenship ended by renunciation or release. Whether such a person who is also an emigrant keeps the
right of SL čl. 13 is open; as in BIH-2340 the model takes them out of it as an exception, against the conflict.

**No way through the other entity.** CL čl. 12 st. 1 tač. a is for emigrants 'koji su se vratili u Federaciju', and čl. 8 st. 1 tač. b asks for permanent residence in the
Federation on the day of filing: `refused_in_federation_too`.

The same holds for the descendants (tač. b of both paragraphs); not formalized.

**Why a grant by Republika Srpska falls under both laws.** Whoever has the citizenship of Republika Srpska is a citizen of BiH (SL čl. 2 st. 1, RL čl. 2 st. 1), and the
authorities of the entities take the decisions under SL čl. 9 to 14 (SL čl. 31 st. 2). So one decision grants both.

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and SL čl. 32 st. 2 and RL čl. 33 st. 2 send a decision that does not
agree with SL back to the entity. The first says what RL must be, the others are a remedy; neither says that a rule of RL gives way in a given case, so no
`yields` is set.
-/

namespace BihLaw.Findings.Bih3120

/-- A foreigner who once left the territory of BiH, has come back to Republika Srpska and applies for citizenship there. No other ground is at hand: not married to a citizen of
BiH, not stateless or a refugee, not of special interest (RL čl. 12, 16, 17). -/
structure Applicant where
  /-- The applicant left BiH with the intention of settling abroad for good. -/
  intendedToSettleAbroad : Bool
  /-- Full years of approved permanent residence in Republika Srpska before the application. -/
  years : Nat
  /-- The earlier citizenship has ended or need not end by the terms of the point itself (SL čl. 9 st. 1 tač. f, RL čl. 11 st. 1 tač. đ). -/
  earlierCitizenshipSettled : Bool
  /-- The citizenship of the former SFRJ or Kingdom of Yugoslavia was unjustly taken from the applicant (RL čl. 40). -/
  yugoslavCitizenshipTaken : Bool
  /-- Citizenship of BiH once ended by renunciation or release, for the sake of another citizenship (SL čl. 14, RL čl. 28). -/
  lostByRenunciationOrRelease : Bool
  /-- The competent authority has found every other condition of SL čl. 9 st. 1 and RL čl. 11 st. 1 met (age, language, security, income, …), and no ground of SL
  čl. 9 st. 2 or RL čl. 11 st. 2 against it. A finding made in the case, not a reading of those terms. -/
  sharedConditionsFound : Bool
  deriving Repr

/-- The answer to the application. -/
inductive Outcome where
  | granted
  | refused
  deriving DecidableEq, Repr

def stateSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := article }

/-- SL čl. 14: 'Lice kojem je državljanstvo BiH, radi sticanja ili zadržavanja državljanstva druge države, prestalo odricanjem ili otpustom, može podnijeti zahtjev
za ponovno sticanje …'. Taken as an exception to čl. 13 out of caution (header). -/
def reacquisition : Exception Applicant :=
  { source := stateSource "čl. 14", holds := fun s => s.lostByRenunciationOrRelease = true }

/-- SL čl. 13 st. 1 tač. a (quoted above). Conditions: an emigrant; returned to BiH, which every applicant of this type has; the conditions of čl. 9 other than st. 1
tač. b and f. Allowed, as a right: the citizenship is granted. -/
def stateNorm : Norm Applicant Outcome :=
  { source := stateSource "čl. 13 st. 1 tač. a"
    scope := fun s => s.intendedToSettleAbroad = true ∧ s.sharedConditionsFound = true
    exceptions := [reacquisition]
    deontic := .permission fun _ c => c = .granted }

/-- RL čl. 11 st. 1 tač. b, and tač. đ with čl. 40. -/
def Applicant.meetsResidenceAndRenunciation (s : Applicant) : Prop :=
  3 ≤ s.years ∧ (s.earlierCitizenshipSettled = true ∨ (s.intendedToSettleAbroad = true ∧ s.yugoslavCitizenshipTaken = true))

/-- RL čl. 13 st. 1 tač. a with čl. 11, 28 and 40, `freed` saying whom čl. 13 frees from tač. b and đ. It governs every application of such a person. Compliant: granted only
if the other conditions are met and the applicant meets tač. b and đ, is freed from them, or comes under čl. 28 (whose own conditions are left out, which only
makes the collision harder to prove). -/
def rsRule (freed : Applicant → Prop) : Norm Applicant Outcome :=
  { source := rsSource "čl. 11 st. 1 tač. b, đ, čl. 13 st. 1 tač. a"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted →
      s.sharedConditionsFound = true ∧ (s.meetsResidenceAndRenunciation ∨ freed s ∨ s.lostByRenunciationOrRelease = true) }

/-- As printed, 'uz ispunjavanje uslova iz člana 11.': čl. 13 frees nobody. -/
def rsNorm : Norm Applicant Outcome := rsRule fun _ => False

/-- The part of BiH in which each application of this type is made is Republika Srpska, so CL čl. 8 st. 1 tač. b and čl. 12 st. 1 tač. a, which both ask for return to or
residence in the Federation, never allow a grant. -/
def fbihNorm : Norm Applicant Outcome :=
  { source := fbihSource "čl. 8 st. 1 tač. b, čl. 12 st. 1 tač. a"
    scope := fun _ => True
    deontic := .duty fun _ c => c ≠ .granted }

def witness : Applicant :=
  { intendedToSettleAbroad := true, years := 0, earlierCitizenshipSettled := false, yugoslavCitizenshipTaken := false,
    lostByRenunciationOrRelease := false, sharedConditionsFound := true }

theorem unsettled : ¬ Settled stateNorm rsNorm ∧ ¬ Settled rsNorm stateNorm :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every returned emigrant who lacks the three years, or keeps the earlier citizenship without the help of čl. 40. -/
theorem collide_of (s : Applicant) (hi : s.intendedToSettleAbroad = true) (hr : s.lostByRenunciationOrRelease = false)
    (hc : s.sharedConditionsFound = true)
    (hb : s.years < 3 ∨ (s.earlierCitizenshipSettled = false ∧ s.yugoslavCitizenshipTaken = false)) : Collide stateNorm rsNorm s := by
  refine ⟨⟨⟨hi, hc⟩, fun e he => ?_⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl, fun h => ?_⟩
  · cases List.mem_singleton.1 he
    exact fun hx => Bool.false_ne_true (hr.symm.trans hx)
  · rcases (h rfl).2 with ⟨hy, hf⟩ | hf | hf
    · rcases hb with hb | ⟨he, ht⟩
      · omega
      · rcases hf with hf | ⟨_, hf⟩
        · exact Bool.false_ne_true (he.symm.trans hf)
        · exact Bool.false_ne_true (ht.symm.trans hf)
    · exact hf
    · exact Bool.false_ne_true (hr.symm.trans hf)

/-- The witness in words: a man left Banja Luka for Australia in 1970 to settle there for good and became an Australian citizen; his Yugoslav citizenship ended, and it was not unjustly
taken from him. He has now come back to Banja Luka and applies at once, keeping his Australian citizenship; everything else is found met. SL gives him a right to
citizenship as a returned emigrant. RL calls him an emigrant too, but asks for three years of residence and the end of the Australian citizenship. -/
theorem conflict : GenuineConflict stateNorm rsNorm :=
  ⟨witness, collide_of witness rfl rfl rfl (Or.inl (by decide)), unsettled⟩

/-- Only the three years are missing: the earlier citizenship has ended. -/
theorem conflict_residence_only : GenuineConflict stateNorm rsNorm :=
  ⟨{ witness with earlierCitizenshipSettled := true }, collide_of _ rfl rfl rfl (Or.inl (by decide)), unsettled⟩

/-- The emigrant of RL čl. 40, freed from giving up the earlier citizenship, still lacks the three years. -/
theorem conflict_under_cl_40 : GenuineConflict stateNorm rsNorm :=
  ⟨{ witness with yugoslavCitizenshipTaken := true }, collide_of _ rfl rfl rfl (Or.inl (by decide)), unsettled⟩

/-- Only the earlier citizenship stands in the way: three years have passed. -/
theorem conflict_after_three_years : GenuineConflict stateNorm rsNorm :=
  ⟨{ witness with years := 3 }, collide_of _ rfl rfl rfl (Or.inr ⟨rfl, rfl⟩), unsettled⟩

/-- The Federation refuses him too, so the right of SL is open through neither entity. -/
theorem refused_in_federation_too : ∀ c, (∀ f, fbihNorm.deontic = .duty f → f witness c) → c = .refused := by
  intro c h
  cases c with
  | refused => rfl
  | granted => exact absurd rfl (h _ rfl)

/-! ## Controls -/

/-- The reading not taken: 'uz' is a slip for 'bez', so čl. 13 frees emigrants from tač. b and đ. -/
theorem no_collision_if_uz_means_bez (s : Applicant) : ¬ Collide stateNorm (rsRule fun s => s.intendedToSettleAbroad = true) s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, Or.inr (Or.inl ha.1.1)⟩

/-- With three years of residence and the earlier citizenship settled, the two laws agree. -/
theorem no_collision_if_cl_11_met (s : Applicant) (h : s.meetsResidenceAndRenunciation) : ¬ Collide stateNorm rsNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, Or.inl h⟩

end BihLaw.Findings.Bih3120
