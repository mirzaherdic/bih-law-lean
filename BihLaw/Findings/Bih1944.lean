import BihLaw.Defects

/-!
# BIH-1944 (rejected): regaining citizenship after release: the decision on its end is enclosed in a certified transcript, and the six months of the FBiH citizenship rulebook čl. 38 st. 2 run from the transcript

Formalized in MH-1402. Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva … (Službene novine Federacije BiH 85/16, 38/22, 26/25).

* Čl. 29 st. 1 tač. c: the party encloses the 'akt (rješenje) nadležnog organa o prestanku državljanstva Bosne i Hercegovine po osnovu odricanja ili
  otpusta'.
* Čl. 38 st. 1: 'Dokumentacija koja se prilaže uz prijavu, odnosno zahtjev, utvrđena ovim pravilnikom, mora biti u originalu ili ovjerenom prijepisu
  od nadležnog organa ili notara.' St. 2: 'Dokumentacija iz stava (1) ovog člana ne smije biti starija od šest mjeseci, osim izvoda iz matičnih
  knjiga koji imaju neograničeni rok važenja …'.
* Zakon o državljanstvu Federacije čl. 13: the applicant needs 'odobren privremeni boravak na teritoriji Bosne i Hercegovine najmanje godinu dana
  neposredno prije podnošenja zahtjeva' or permanent residence.

**The reading taken.** St. 2 limits the age of the 'dokumentacija iz stava (1)', and st. 1 says what that is: the original **or** the certified
transcript. A certified transcript is a document of its own, made on the day of certification. So the applicant has the old decision copied and
certified, and what they enclose is some days old. The rulebook itself needs this reading: it also asks, under the same limit, for the
certificate of completed primary, secondary or higher education (čl. 24 st. 1 tač. c, through čl. 29 st. 1 tač. d), which is issued once and is nearly
always years old. The duty can then be met by everyone it governs (`not_defect`).

**The reading not taken.** If the age were that of the act copied, whatever is enclosed, the duty would be impossible for everyone who qualifies by a
year's temporary residence (`impossible_if_age_of_act`), and most school certificates would be useless too. The text does not say so.

Days are calendar days on one line; six months are counted as 181 days, their shortest length.
-/

namespace BihLaw.Findings.Bih1944

open BihLaw

/-- A request to regain the citizenship under čl. 13 of the law. -/
structure Request where
  /-- the day of the decision that ended the citizenship -/
  decision : Nat
  /-- the day the request is made -/
  made : Nat
  /-- the citizenship ended before it is asked for again -/
  after : decision ≤ made
  /-- qualifies by a year's temporary residence, not by permanent residence -/
  byTemporaryResidence : Bool
  /-- leave to stay as a foreigner is had only after the citizenship ended, so the year lies between -/
  year : byTemporaryResidence = true → decision + 365 ≤ made

/-- What is enclosed as the decision (čl. 38 st. 1). -/
inductive Enclosure where
  | original
  /-- a transcript certified by the competent authority or a notary on the given day -/
  | certifiedTranscript (day : Nat)
  deriving Repr

/-- The day of the document enclosed. -/
def Enclosure.day (r : Request) : Enclosure → Nat
  | .original => r.decision
  | .certifiedTranscript d => d

/-- The transcript is made after the decision and before the request. -/
def Enclosure.Exists (r : Request) : Enclosure → Prop
  | .original => True
  | .certifiedTranscript d => r.decision ≤ d ∧ d ≤ r.made

def sixMonths : Nat := 181

/-- Čl. 38 st. 2 with čl. 29 st. 1 tač. c. Condition encoded: a request under čl. 13 of the law (every situation). Compliant: the decision is enclosed
in a form of st. 1 that can exist, and the document enclosed is not older than six months. -/
def fresh : Norm Request Enclosure :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
        gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 38 st. 2" }
    enacted := 20161029
    scope := fun _ => True
    deontic := .duty fun r e => e.Exists r ∧ r.made ≤ e.day r + sixMonths }

/-- Every applicant can comply: a transcript certified on the day of the request. -/
theorem not_defect : ¬ ImpossibleDuty fresh :=
  not_impossibleDuty_of_meetable (n := fresh) rfl fun r _ =>
    ⟨.certifiedTranscript r.made, ⟨r.after, Nat.le_refl _⟩, Nat.le_add_right _ _⟩

/-- The limit under the reading **not** taken: the age is that of the decision, in whatever form it is enclosed. -/
def freshAct : Norm Request Enclosure :=
  { fresh with deontic := .duty fun r e => e.Exists r ∧ r.made ≤ r.decision + sixMonths }

/-- Released on day 0, back years later, applying after a year's temporary residence on day 3650. -/
def returned : Request :=
  { decision := 0, made := 3650, after := by decide, byTemporaryResidence := true, year := fun _ => by decide }

theorem impossible_if_age_of_act : ImpossibleDuty freshAct :=
  (impossibleDuty_iff (n := freshAct) rfl).2
    ⟨returned, Norm.applies_of_no_exceptions rfl trivial, fun _ h => absurd h.2 (by decide)⟩

end BihLaw.Findings.Bih1944
