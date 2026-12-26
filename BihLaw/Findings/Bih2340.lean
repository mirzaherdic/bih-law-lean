import BihLaw.Defeasible

/-!
# BIH-2340: an emigrant who left Republika Srpska and returned to the Federation: no facilitated acquisition (FBiH Zakon o državljanstvu čl. 12 st. 1 tač. a, st. 3) vs a right of every emigrant who returned to BiH (Zakon o državljanstvu BiH čl. 13 st. 1 tač. a)

Formalized in MH-1766. "SL": Zakon o državljanstvu Bosne i Hercegovine (official consolidated text, Službeni glasnik BiH 22/16). "CL": Zakon o
državljanstvu Federacije Bosne i Hercegovine (Službene novine Federacije BiH 34/16). "RL": Zakon o državljanstvu Republike Srpske (59/14).

* SL čl. 13 st. 1: 'Slijedeća lica imaju pravo da dobiju državljanstvo BiH na osnovu zahtjeva bez ispunjavanja uslova iz člana 9. stav (1), tač. b)
  i f). a) emigranti koji su se vratili u Bosnu i Hercegovinu'. Tač. b: three years of permanent residence; tač. f: giving up the earlier
  citizenship. The other conditions of čl. 9 stay. SL čl. 31 st. 2: the authorities of the entities decide.
* CL čl. 12 st. 1: 'Sljedeća lica imaju pravo dobiti državljanstvo Federacije na osnovu zahtjeva bez ispunjavanja uvjeta iz člana 8. stav (1) tač. b)
  i f) ovog zakona i to: a) emigranti koji su se vratili u Federaciju'. St. 3: 'U smislu ovog zakona, pod pojmom emigrant smatra se lice koje se
  iselilo sa teritorije Federacije s namjerom da se stalno nastani u inozemstvu.'
* CL čl. 8 st. 1: 'Stranac … može steći državljanstvo Federacije naturalizacijom ako ispunjava sljedeće uvjete: … b) da ima odobren stalni boravak na
  teritoriji Bosne i Hercegovine najmanje tri godine prije podnošenja zahtjeva, s tim da u momentu podnošenja zahtjeva ima stalni boravak na teritoriji
  Federacije; … f) da se odrekne ili da mu na neki drugi način prestane ranije državljanstvo …'.

**Why CL forbids the grant.** CL has no sentence 'other emigrants are refused'. The ban follows from čl. 8 ('ako ispunjava'), which governs every
foreigner, and čl. 12, which frees only the persons it lists ('i to'). Whoever is not listed needs tač. b and f.

**Who is an emigrant under SL?** SL does not define the word. The model asks for the most the word can ask: departure from the territory of BiH with the
intention of settling abroad for good, the words of CL čl. 12 st. 3 with BiH for the Federation. The reading not taken, that the entity law says who is
an emigrant for SL too, is the control `no_collision_if_entity_law_defines_emigrant`. CL limits its definition to itself ('U smislu ovog zakona'), and
SL čl. 1 st. 2 binds the entity laws to SL, not the reverse.

**No way through the other entity.** RL čl. 14 counts the applicant as an emigrant, but čl. 13 st. 1 frees only 'iseljenici koji su se vratili u Republiku
Srpsku', and even from them it asks for the conditions of čl. 11, three years of permanent residence in Republika Srpska among them: `refused_in_rs_too`.

**SL čl. 14.** It opens a way of its own, on residence, to a person whose citizenship of BiH ended by renunciation or release. Whether such a person who
is also an emigrant keeps the right of čl. 13 is open. The model takes them out of čl. 13 as an exception, against the conflict; the witness never had that
citizenship ended so (left in 1970, and ceased to be a Yugoslav citizen in the 1970s).

**Priority.** Different legal orders. SL čl. 1 st. 2 asks entity laws to agree with it, and CL čl. 1 says it regulates 'u skladu sa' SL: both name what CL
must be, and neither says that a rule of CL gives way in a given case, so no `yields` is set.
-/

namespace BihLaw.Findings.Bih2340

/-- A part of the territory of BiH, by today's borders. -/
inductive Place where
  | federation
  | republikaSrpska
  | brcko
  deriving DecidableEq, Repr

/-- A foreigner who once left the territory of BiH, has come back and applies for citizenship. No other ground of CL is at hand: the applicant is not married to
a citizen of BiH (čl. 9), not stateless or a refugee (čl. 11), and no former citizen of the Federation (čl. 13). -/
structure Applicant where
  /-- The part of BiH the applicant left. -/
  leftFrom : Place
  /-- The applicant left with the intention of settling abroad for good. -/
  intendedToSettleAbroad : Bool
  /-- The part of BiH the applicant has returned to and lives in. -/
  returnedTo : Place
  /-- Full years of approved permanent residence in BiH before the application, all of them where the applicant now lives. -/
  years : Nat
  /-- The earlier citizenship has ended or need not end (SL čl. 9 st. 1 tač. f, CL čl. 8 st. 1 tač. f, RL čl. 11 st. 1 tač. đ). -/
  earlierCitizenshipSettled : Bool
  /-- Citizenship of BiH once ended by renunciation or release, for the sake of another citizenship (SL čl. 14). -/
  lostByRenunciationOrRelease : Bool
  /-- The competent authority has found every other condition of SL čl. 9 st. 1 and CL čl. 8 st. 1 met (age, language, security, income, …), and no
  ground of SL čl. 9 st. 2 or CL čl. 8 st. 2 against it. A finding made in the case, not a reading of those terms. -/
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

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := article }

/-- SL čl. 14: 'Lice kojem je državljanstvo BiH, radi sticanja ili zadržavanja državljanstva druge države, prestalo odricanjem ili otpustom, može
podnijeti zahtjev za ponovno sticanje …'. Taken as an exception to čl. 13 out of caution (header). -/
def reacquisition : Exception Applicant :=
  { source := stateSource "čl. 14", holds := fun s => s.lostByRenunciationOrRelease = true }

/-- SL čl. 13 st. 1 tač. a, with `emigrant` the reading of the undefined word. Conditions: an emigrant; returned to BiH, which every applicant of this
type has; the conditions of čl. 9 other than st. 1 tač. b and f. Allowed, as a right: the citizenship is granted. -/
def stateRule (emigrant : Applicant → Prop) : Norm Applicant Outcome :=
  { source := stateSource "čl. 13 st. 1 tač. a"
    scope := fun s => emigrant s ∧ s.sharedConditionsFound = true
    exceptions := [reacquisition]
    deontic := .permission fun _ c => c = .granted }

/-- CL čl. 12 st. 3: left the territory of the Federation with the intention of settling abroad for good. -/
def Applicant.emigrantOfFederation (s : Applicant) : Prop :=
  s.leftFrom = .federation ∧ s.intendedToSettleAbroad = true

/-- CL čl. 12 st. 1 tač. a: an emigrant in the sense of st. 3 who returned to the Federation, freed from čl. 8 st. 1 tač. b and f. -/
def Applicant.freedByFbihLaw (s : Applicant) : Prop :=
  s.emigrantOfFederation ∧ s.returnedTo = .federation

/-- CL čl. 8 st. 1 tač. b and f. -/
def Applicant.meetsFbihResidenceAndRenunciation (s : Applicant) : Prop :=
  3 ≤ s.years ∧ s.returnedTo = .federation ∧ s.earlierCitizenshipSettled = true

/-- CL čl. 8 st. 1 with čl. 12 st. 1 tač. a and st. 3 (quoted above). It governs every application for the citizenship of the Federation. Compliant:
granted only if the other conditions are met and the applicant either meets tač. b and f or is freed from them by čl. 12. -/
def fbihNorm : Norm Applicant Outcome :=
  { source := fbihSource "čl. 8 st. 1, čl. 12 st. 1 tač. a, st. 3"
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted →
      s.sharedConditionsFound = true ∧ (s.meetsFbihResidenceAndRenunciation ∨ s.freedByFbihLaw) }

/-- The ordinary sense: left BiH, whatever part of it, with the intention of settling abroad for good. -/
def stateNorm : Norm Applicant Outcome := stateRule fun s => s.intendedToSettleAbroad = true

/-- RL čl. 13 st. 1 tač. a with čl. 11 st. 1 tač. b and đ: 'Lica koja imaju pravo da dobiju državljanstvo Republike Srpske na osnovu zahtjeva uz ispunjavanje
uslova iz člana 11. ovog zakona su: a) iseljenici koji su se vratili u Republiku Srpsku'; 'da ima odobren stalni boravak na teritoriji Republike Srpske
najmanje tri godine prije podnošenja zahtjeva'. An applicant who is no such emigrant falls under čl. 11 itself, with the same residence. -/
def rsNorm : Norm Applicant Outcome :=
  { source :=
      { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
        gazette := "Službeni glasnik Republike Srpske 59/14", article := "čl. 11 st. 1, čl. 13 st. 1 tač. a" }
    scope := fun _ => True
    deontic := .duty fun s c => c = .granted →
      3 ≤ s.years ∧ s.returnedTo = .republikaSrpska ∧ s.earlierCitizenshipSettled = true }

def witness : Applicant :=
  { leftFrom := .republikaSrpska, intendedToSettleAbroad := true, returnedTo := .federation, years := 0,
    earlierCitizenshipSettled := false, lostByRenunciationOrRelease := false, sharedConditionsFound := true }

theorem unsettled (e : Applicant → Prop) : ¬ Settled (stateRule e) fbihNorm ∧ ¬ Settled fbihNorm (stateRule e) :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id

/-- Every emigrant from another part of BiH who lacks the three years or keeps the earlier citizenship, wherever in BiH the applicant now lives. -/
theorem collide_of (s : Applicant) (hi : s.intendedToSettleAbroad = true) (hl : s.leftFrom ≠ .federation)
    (hr : s.lostByRenunciationOrRelease = false) (hc : s.sharedConditionsFound = true)
    (hb : s.years < 3 ∨ s.earlierCitizenshipSettled = false) : Collide stateNorm fbihNorm s := by
  refine ⟨⟨⟨hi, hc⟩, fun e he => ?_⟩, Norm.applies_of_no_exceptions rfl trivial, .granted, rfl, fun h => ?_⟩
  · cases List.mem_singleton.1 he
    exact fun hx => Bool.false_ne_true (hr.symm.trans hx)
  · rcases (h rfl).2 with ⟨hy, _, hf⟩ | ⟨⟨hfed, _⟩, _⟩
    · rcases hb with hb | hb
      · omega
      · exact Bool.false_ne_true (hb.symm.trans hf)
    · exact hl hfed

/-- The witness in words: a man left Banja Luka for Australia in 1970 to settle there for good and became an Australian citizen. He has now come back to
BiH, to Sarajevo, and applies at once, keeping his Australian citizenship; everything else is found met. The state law gives him a right to citizenship as
an emigrant who returned to BiH. The FBiH law does not count him as an emigrant, because he did not leave the territory of the Federation, and
without three years of residence it does not let the Federal Ministry grant it. -/
theorem conflict : GenuineConflict stateNorm fbihNorm :=
  ⟨witness, collide_of witness rfl (fun h => Place.noConfusion h) rfl rfl (Or.inl (by decide)), unsettled _⟩

/-- The same when only the earlier citizenship stands in the way: he has lived in Sarajevo for three years. -/
theorem conflict_after_three_years : GenuineConflict stateNorm fbihNorm :=
  ⟨{ witness with years := 3 }, collide_of _ rfl (fun h => Place.noConfusion h) rfl rfl (Or.inr rfl), unsettled _⟩

/-- Republika Srpska refuses him too, so the right of the state law is open through neither entity. -/
theorem refused_in_rs_too : ∀ c, (∀ f, rsNorm.deontic = .duty f → f witness c) → c = .refused := by
  intro c h
  cases c with
  | refused => rfl
  | granted => exact absurd (h _ rfl rfl).1 (by decide)

/-! ## Controls -/

/-- The reading not taken: if 'emigranti' in the state law meant only those the entity law calls so, nothing would collide for one who returned to the
Federation. -/
theorem no_collision_if_entity_law_defines_emigrant (s : Applicant) (h : s.returnedTo = .federation) :
    ¬ Collide (stateRule Applicant.emigrantOfFederation) fbihNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, Or.inr ⟨ha.1.1, h⟩⟩

/-- An emigrant who left the territory of the Federation and returned there: the two laws agree. -/
theorem no_collision_for_emigrant_of_federation (s : Applicant) (hl : s.leftFrom = .federation) (h : s.returnedTo = .federation) :
    ¬ Collide stateNorm fbihNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, Or.inr ⟨⟨hl, ha.1.1⟩, h⟩⟩

/-- With three years in the Federation and the earlier citizenship given up, ordinary naturalisation is open. -/
theorem no_collision_if_ordinary_conditions_met (s : Applicant) (h : s.meetsFbihResidenceAndRenunciation) :
    ¬ Collide stateNorm fbihNorm s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => ⟨ha.1.2, Or.inl h⟩

end BihLaw.Findings.Bih2340
