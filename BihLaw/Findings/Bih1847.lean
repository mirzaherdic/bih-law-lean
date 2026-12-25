import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1847 (rejected): suit on a collective agreement without conciliation first (FBiH Zakon o radu čl. 149 vs Zakon o mirnom rješavanju radnih sporova čl. 6 st. 1–2, 21)

Formalized in MH-1350. Zakon o radu ("ZR"): Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24. Zakon o
mirnom rješavanju radnih sporova ("ZM"): Službene novine Federacije BiH 49/21, in force 1. 7. 2021.

* ZR čl. 149: 'Strane kolektivnog ugovora kao i radnici … mogu pred nadležnim sudom zahtijevati zaštitu prava iz kolektivnog ugovora.'
* ZM čl. 6 st. 1: '… ako strane nisu dogovorile način mirnog rješavanja spora, provodi se postupak mirenja u skladu sa ovim zakonom.'
* ZM čl. 6 st. 2: 'Ako se postupak … ne okonča u razumnom roku, koji ne može biti duži od 30 dana ili se postupak mirenja okonča neuspješno, strane
  u sporu imaju pravo podnijeti tužbu nadležnom sudu …'

**Does ZM čl. 6 bar an earlier suit? No.** It says when the parties may sue, not that they may not before. The a contrario reading
the candidate rested on does not fit the act:
1. Čl. 7 st. 2 gives the right to sue in the same words for individual disputes, whose conciliation is voluntary (st. 1 'mogu se dogovoriti').
   The words cannot carry a bar there, so they do not carry one in čl. 6 st. 2.
2. Čl. 3 st. 1: the parties 'dobrovoljno odlučuju o mirnom rješavanju'. Čl. 11 st. 6–7, for the disputes of čl. 6 and 7 alike: the other party
   says 'da li prihvata mirno rješavanje spora', and may refuse or stay silent. 'Provodi se … u skladu sa ovim zakonom' includes that.
3. Čl. 15 st. 1 makes conciliation a duty in activities of public interest, 'izuzetno od člana 3.'; it would be no exception if čl. 6 ordered it always.
4. Čl. 1 st. 2: the procedure is opened and conducted 'ako o njemu nije odlučeno pravomoćnom sudskom odlukom'. Only a final judgment closes the
   conciliation, so a suit may come before it.
5. Where the legislator wants a step before the suit it says so: ZR čl. 114 st. 3 'Zaštitu povrijeđenog prava pred nadležnim sudom ne može
   zahtijevati radnik koji prethodno …'.
6. 'Provodi se postupak mirenja' comes from ZR čl. 150 st. 1 (no longer applied, ZM čl. 32), which stood beside čl. 149 and named no bar to its suit.

So ZM čl. 6 st. 2 is a permission, and two permissions do not collide (`not_genuine`). In activities of public interest the parties must start the
conciliation in three days (čl. 15 st. 1); that is met beside a suit (`suit_beside_conciliation`). The theorem `conflict_if_bar` shows that the
rejection rests on this reading.
-/

namespace BihLaw.Findings.Bih1847

/-- A collective dispute on rights under a collective agreement. -/
structure Dispute where
  /-- The claimant is a party to the agreement (ZR čl. 149), so a party to a collective dispute (ZM čl. 2 tač. b). -/
  partyToAgreement : Bool
  /-- The parties agreed on a way of settling the dispute (ZM čl. 6 st. 1). -/
  agreedOtherWay : Bool
  /-- The conciliation failed, or was not finished in a reasonable time of at most 30 days (ZM čl. 6 st. 2). -/
  conciliationOver : Bool
  /-- An activity of public interest (ZM čl. 15 st. 1). -/
  publicInterest : Bool
  deriving Repr

/-- What the party does. -/
structure Conduct where
  sues : Bool
  /-- Proposes conciliation within three days (ZM čl. 11, 15 st. 1). -/
  startsConciliation : Bool
  deriving Repr

def labourLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

def disputesLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
    gazette := "Službene novine Federacije BiH 49/21", article }

/-- ZR čl. 149 (quoted above). Condition: a party to the agreement. Allowed: to sue. It gives way to another law (čl. 1 'ako drugim zakonom …
nije drugačije određeno'). -/
def maySue : Norm Dispute Conduct :=
  { source := labourLaw "čl. 149"
    enacted := 20160414
    scope := fun d => d.partyToAgreement = true
    yields := fun s => s.rank = .law ∧ s.act ≠ "Zakon o radu"
    deontic := .permission fun _ c => c.sues = true }

/-- ZM čl. 6 st. 2 (quoted above), as written. Conditions: no other way agreed (st. 1), the conciliation is over. Allowed: to sue. It gives way to
another law (čl. 1 st. 1 'ako drugim zakonom nije drugačije određeno'). -/
def maySueAfter : Norm Dispute Conduct :=
  { source := disputesLaw "čl. 6 st. 2"
    enacted := 20210701
    scope := fun d => d.partyToAgreement = true ∧ d.agreedOtherWay = false ∧ d.conciliationOver = true
    yields := fun s => s.rank = .law ∧ s.act ≠ "Zakon o mirnom rješavanju radnih sporova"
    deontic := .permission fun _ c => c.sues = true }

/-- Both laws only allow a suit: nothing collides. -/
theorem not_genuine : ¬ GenuineConflict maySue maySueAfter := fun ⟨_, h, _⟩ => h.2.2

/-- Both govern a dispute whose conciliation failed, so the result is not one of disjoint cases. -/
theorem both_apply : maySue.applies ⟨true, false, true, false⟩ ∧ maySueAfter.applies ⟨true, false, true, false⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩⟩

/-- ZM čl. 15 st. 1: 'strane u kolektivnom sporu dužne su pokrenuti postupak mirenja u roku tri dana'. -/
def MeetsPublicInterestDuty (d : Dispute) (c : Conduct) : Prop := d.publicInterest = true → c.startsConciliation = true

/-- A party that must start the conciliation can do so and sue. -/
theorem suit_beside_conciliation (d : Dispute) : ∃ c : Conduct, c.sues = true ∧ MeetsPublicInterestDuty d c :=
  ⟨⟨true, true⟩, rfl, fun _ => rfl⟩

/-! ## The reading not taken -/

/-- ZM čl. 6 st. 1–2 and 21 read a contrario: no suit before the conciliation is over. -/
def barUntilOver : Norm Dispute Conduct :=
  { maySueAfter with
    scope := fun d => d.partyToAgreement = true ∧ d.agreedOtherWay = false ∧ d.conciliationOver = false
    deontic := .duty fun _ c => c.sues = false }

/-- On that reading a union that sues at once would be allowed to by one law and not by the other, and each law gives way to the other. -/
theorem conflict_if_bar : GenuineConflict maySue barUntilOver :=
  ⟨⟨true, false, false, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨true, false⟩, rfl, Bool.noConfusion⟩,
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩),
    fun h => h.2 .express (Or.inl ⟨rfl, by decide⟩)⟩

end BihLaw.Findings.Bih1847
