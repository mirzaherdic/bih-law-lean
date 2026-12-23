import BihLaw.Defects

/-!
# BIH-0931: the principled urban planning consent before the land is put up for auction (HNK Zakon o prostornom uređenju čl. 51 st. 3): not an impossible duty

Rejected in MH-893. Hercegovačko-neretvanski kanton, Zakon o prostornom uređenju (Narodne novine Hercegovačko-neretvanske županije
4/04, 4/14, 16/25; the amending laws applied in `corpus/`, no official consolidation; čl. 51 and 52 are text of 4/04).

* čl. 51 st. 3: 'Za gradnju na zemljištu koje se stječe licitacijom ili neposrednom pogodbom, investitor pribavlja načelnu urbanističku
  suglasnost prije dodjeljivanja ili stavljanja na licitaciju odnosnog zemljišta.'
* st. 4: 'Urbanističkom suglasnošću iz stavka 3. ovoga članka utvrđuju se osnovni uvjeti za gradnju na odnosnom zemljištu. Investitor,
  koji je postao vlasnik zemljišta putem licitacije ili neposrednom pogodbom, zatražit će dopunu rješenja …'
* čl. 52 st. 1: the request contains data on the parcel, the kind and description of the building, the preliminary design and the
  reasons. It asks for no title to the land and no call for an auction; st. 3 of čl. 51 itself has the consent obtained by someone who
  does not own the land yet.

**The candidate** took a builder who learns of the land from the call, when the time for the consent is over. **What the text says**:
the step comes before the auction, and before it any prospective investor may ask for the consent for any parcel. Nothing in the act makes
that impossible for this builder; what is missing is knowledge of the coming auction, a fact that makes the duty hard to meet, not
impossible ("a duty that is costly, slow or hard" is not this kind, `docs/method/defects.md`). The builder without a consent has missed a
step the law sets before the auction. So in every situation the duty governs some conduct meets it (`meetable`).

**The reading the candidate needs** (`impossible_if_only_after_call`): only what the winning builder does after the call counts. The
text has no such limit. And on it the duty is still met if a consent obtained before the auction by another (the seller, another
prospective investor) serves the winner (`meetable_if_taken_over`): st. 4 speaks of 'rješenja … iz stavka 3.' and of the investor
'koji je postao vlasnik' without saying that the same person obtained it.

The strict reading of the two alternatives is kept, which is the harder one: for an auction the consent precedes the putting up for
auction, for a direct agreement the award.
-/

namespace BihLaw.Findings.Bih0931

open BihLaw

/-- How the land is acquired. -/
inductive Mode where
  | auction
  | directAgreement
  deriving DecidableEq

/-- An investor who builds on land acquired by auction or direct agreement. -/
structure Acquisition where
  mode : Mode
  /-- the investor learned of the land only from the published call (or offer) -/
  learnedFromCall : Bool

/-- When the consent is obtained. -/
inductive Stage where
  | beforeCall
  | betweenCallAndAward
  | afterAward
  deriving DecidableEq

/-- Who obtains it. -/
inductive Who where
  | builder
  | another
  deriving DecidableEq

structure Conduct where
  who : Who
  stage : Stage

/-- 'prije dodjeljivanja ili stavljanja na licitaciju', each alternative with its way of acquiring the land. -/
def InTime (s : Acquisition) (c : Conduct) : Prop :=
  match s.mode with
  | .auction => c.stage = .beforeCall
  | .directAgreement => c.stage ≠ .afterAward

/-- What counts as the investor's conduct. -/
inductive Reading where
  /-- As written: the investor's own consent, asked for at any time (čl. 51 st. 3, čl. 52). -/
  | asWritten
  /-- The investor's own consent, but one who learned of the land from the call can act only after it. -/
  | onlyAfterCall
  /-- As the last, but a consent another obtained serves the winner. -/
  | takenOver

/-- The conduct each reading counts and leaves possible. -/
def Reading.Possible : Reading → Acquisition → Conduct → Prop
  | .asWritten, _, c => c.who = .builder
  | .onlyAfterCall, s, c => c.who = .builder ∧ (s.learnedFromCall = true → c.stage ≠ .beforeCall)
  | .takenOver, s, c => c.who = .another ∨ (s.learnedFromCall = true → c.stage ≠ .beforeCall)

/-- čl. 51 st. 3 (quoted above). Conditions encoded: none beyond the situation type (building on land acquired by auction or direct
agreement). Compliant: the principled consent is obtained in time, by conduct the reading leaves possible. -/
def principledConsent (r : Reading) : Norm Acquisition Conduct :=
  { source := { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o prostornom uređenju",
                gazette := "Narodne novine Hercegovačko-neretvanske županije 4/04, 4/14, 16/25", article := "čl. 51 st. 3" }
    enacted := 20040616
    scope := fun _ => True
    deontic := .duty fun s c => InTime s c ∧ r.Possible s c }

/-- A consent obtained before the call is in time for both ways of acquiring the land. -/
theorem inTime_beforeCall (s : Acquisition) (w : Who) : InTime s ⟨w, .beforeCall⟩ := by
  unfold InTime
  cases s.mode with
  | auction => rfl
  | directAgreement => exact fun h => Stage.noConfusion h

/-- As written the duty can be met in every situation it governs, also by the builder of the candidate: by asking for the consent
before the land is put up for auction, which needs neither title nor call. -/
theorem meetable : ¬ ImpossibleDuty (principledConsent .asWritten) :=
  not_impossibleDuty_of_meetable (n := principledConsent .asWritten) rfl
    fun s _ => ⟨⟨.builder, .beforeCall⟩, inTime_beforeCall s .builder, rfl⟩

/-- What the candidate needs: were only the builder's conduct after the call counted, the duty would be impossible for a builder who
learned of the auction from the call. The text does not say so. -/
theorem impossible_if_only_after_call : ImpossibleDuty (principledConsent .onlyAfterCall) :=
  ⟨⟨.auction, true⟩, Norm.applies_of_no_exceptions rfl trivial, fun _ ⟨ht, hp⟩ => hp.2 rfl ht⟩

/-- Even then the duty can be met if the winner takes over a consent another obtained before the auction. -/
theorem meetable_if_taken_over : ¬ ImpossibleDuty (principledConsent .takenOver) :=
  not_impossibleDuty_of_meetable (n := principledConsent .takenOver) rfl
    fun s _ => ⟨⟨.another, .beforeCall⟩, inTime_beforeCall s .another, Or.inl rfl⟩

end BihLaw.Findings.Bih0931
