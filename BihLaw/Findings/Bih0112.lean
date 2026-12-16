import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0112: management in restructuring: the bank's organs are dismissed unless keeping them is necessary for the restructuring objectives (ZB RS čl. 223 st. 1 tač. 3) vs the Agency must withdraw the consents of management and supervisory board members when it appoints a special administrator (ZB RS čl. 74 st. 1 tač. 4, čl. 62 st. 1 tač. 4)

Zakon o bankama Republike Srpske (Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25; the
text in `corpus/` has the amendments applied). Formalized in MH-338.

The texts. 'Postupak restrukturiranja sprovodi se u skladu sa slјedećim načelima: … 3) organi upravlјanja i
po potrebi više rukovodstvo banke se razrješavaju, osim kada se, zavisno od konkretnih okolnosti, smatra da
je potpuno ili djelimično zadržavanje organa upravlјanja i višeg rukovodstva neophodno za postizanje cilјeva
restrukturiranja' (čl. 223 st. 1). 'Agencija oduzima saglasnost za obavlјanje funkcije člana uprave, ako: …
4) imenuje privremenog ili posebnog upravnika, ili pokrene postupak likvidacije banke.' (čl. 74 st. 1); the
supervisory board must then dismiss the member within five days (st. 3). 'Agencija oduzima saglasnost za
obavlјanje funkcije člana nadzornog odbora, ako: … 4) Agencija imenuje privremenog ili posebnog upravnika'
(čl. 62 st. 1). Special administration: the Agency appoints one or more special administrators 'ako ocijeni
da bi promjena načina upravlјanja i rukovođenja bankom doprinijela ostvarivanju cilјeva restrukturiranja'
(čl. 239 st. 1), at any point of the restructuring (st. 2); 'Danom donošenja rješenja o uvođenju posebne
uprave, sva ovlašćenja uprave, nadzornog odbora i skupštine akcionara banke preuzima posebni upravnik.'
(st. 4); former members must cooperate with him (st. 5); the decision may limit his functions and powers
(st. 15).

The collision. In a restructuring with special administration in which the Agency judges keeping a member of
the management board necessary for the restructuring objectives, čl. 223 st. 1 tač. 3 lets the bank keep him
('djelimično zadržavanje organa upravlјanja'), and čl. 74 st. 1 tač. 4 obliges the Agency to withdraw his
consent, which ends his membership (st. 3). The same holds for a member of the supervisory board under čl. 62
st. 1 tač. 4 (`conflict_supervisory`).

Modelling choices.
* Open term: 'smatra da je potpuno ili djelimično zadržavanje … neophodno za postizanje cilјeva
  restrukturiranja': the Agency determines it. The conflict is proved on the hypothesis that it does so in a
  case where it also appoints a special administrator.
* Conduct: the member's fate: kept on the board (his consent kept), kept as a senior manager or employee
  below the board (consent withdrawn), or removed. Keeping him below the board honours both norms, so the
  collision is about keeping him **on the board**; 'zadržavanje organa upravlјanja' is read to cover that.
* Priority: one act, legal order and rank; the scopes cross (čl. 223 also covers restructuring without any
  administrator, čl. 74 st. 1 tač. 4 also temporary administration and liquidation and needs no
  determination of necessity); no clause on priority: `unsettled_within_act_of_incomparable`.
* Doubts for the cross-check. (1) Under special administration every power of the board passes to the
  administrator (čl. 239 st. 4), so keeping a member on the board keeps his mandate and consent rather than
  his powers, unless the decision limits the administrator's powers (st. 15) and the limited powers stay
  with the board, which the law does not say. (2) Čl. 223 is a list of principles of the procedure; it can be
  read as guiding the Agency's choice of measures (if keeping the board is necessary, the Agency should not
  appoint a special administrator, whose condition in čl. 239 st. 1 is that a change of management would
  help), which would make the two complementary. Read so, the finding would be rejected; the text gives no
  clause that orders them, so the conflict is proved on the literal reading.
-/

namespace BihLaw.Findings.Bih0112

/-- A bank with its seat in Republika Srpska under the Agency's measures. -/
structure Case where
  /-- The Agency has opened restructuring (čl. 231). -/
  restructuring : Bool
  /-- The Agency appoints a special administrator (čl. 239). -/
  specialAdministrator : Bool
  /-- The Agency appoints a temporary administrator (čl. 210 ff.). -/
  temporaryAdministrator : Bool
  /-- The Agency opens liquidation of the bank. -/
  liquidation : Bool
  deriving Repr

/-- What happens to the member of the board in question. -/
inductive Fate where
  /-- Kept on the board: his consent and mandate continue. -/
  | keptOnBoard
  /-- Kept below the board, as a senior manager or employee; his consent is withdrawn. -/
  | keptBelowBoard
  | removed
  deriving Repr, DecidableEq

def zbSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o bankama Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25", article }

/-- Čl. 223 st. 1 tač. 3. -/
def necessary : OpenTerm Case :=
  { term := "zavisno od konkretnih okolnosti, smatra da je potpuno ili djelimično zadržavanje organa upravlјanja i višeg rukovodstva neophodno za postizanje cilјeva restrukturiranja"
    source := zbSource "čl. 223 st. 1 tač. 3"
    decidedBy := "Agencija za bankarstvo Republike Srpske"
    why := "an assessment 'zavisno od konkretnih okolnosti' against the restructuring objectives; the law gives no criteria" }

/-- Čl. 223 st. 1 tač. 3: "organi upravlјanja i po potrebi više rukovodstvo banke se razrješavaju, osim kada
se, zavisno od konkretnih okolnosti, smatra da je potpuno ili djelimično zadržavanje organa upravlјanja i
višeg rukovodstva neophodno za postizanje cilјeva restrukturiranja".

Conditions encoded: a restructuring, and the determination that keeping the organs is necessary. Allowed:
keeping the member on the board. -/
def retain : Norm Case Fate :=
  { source := zbSource "čl. 223 st. 1 tač. 3"
    scope := fun s => s.restructuring = true ∧ necessary.Holds s
    deontic := .permission fun _ c => c = .keptOnBoard }

/-- Čl. 74 st. 1 tač. 4: "Agencija oduzima saglasnost za obavlјanje funkcije člana uprave, ako: … 4) imenuje
privremenog ili posebnog upravnika, ili pokrene postupak likvidacije banke."

Conditions encoded: a temporary or special administrator appointed, or liquidation opened. Compliant: the
consent is withdrawn, so the member does not stay on the board. -/
def withdrawManagement : Norm Case Fate :=
  { source := zbSource "čl. 74 st. 1 tač. 4"
    scope := fun s => s.specialAdministrator = true ∨ s.temporaryAdministrator = true ∨ s.liquidation = true
    deontic := .duty fun _ c => c ≠ .keptOnBoard }

/-- Čl. 62 st. 1 tač. 4: "Agencija oduzima saglasnost za obavlјanje funkcije člana nadzornog odbora, ako: …
4) Agencija imenuje privremenog ili posebnog upravnika".

Conditions encoded: a temporary or special administrator appointed. Compliant: the member does not stay on
the board. -/
def withdrawSupervisory : Norm Case Fate :=
  { source := zbSource "čl. 62 st. 1 tač. 4"
    scope := fun s => s.specialAdministrator = true ∨ s.temporaryAdministrator = true
    deontic := .duty fun _ c => c ≠ .keptOnBoard }

/-- A restructuring with special administration. -/
def witness : Case :=
  { restructuring := true, specialAdministrator := true, temporaryAdministrator := false, liquidation := false }

/-- A restructuring without any administrator (for the comparison of scopes). -/
def noAdministrator : Case := { witness with specialAdministrator := false }

/-- Temporary administration outside restructuring (for the comparison of scopes). -/
def temporary : Case :=
  { restructuring := false, specialAdministrator := false, temporaryAdministrator := true, liquidation := false }

theorem retain_applies {s : Case} (hr : s.restructuring = true) (h : necessary.Holds s) : retain.applies s :=
  Norm.applies_of_no_exceptions rfl ⟨hr, h⟩

/-- The witness in words: the Agency opens restructuring of a bank in Republika Srpska and appoints a special
administrator (čl. 239 st. 1), limiting his powers as st. 15 allows, and judges that keeping the member of the
management board in charge of finance is necessary for the restructuring objectives. Čl. 223 st. 1 tač. 3
allows keeping him ('djelimično zadržavanje organa upravlјanja'); čl. 74 st. 1 tač. 4 obliges the Agency to
withdraw his consent, and the supervisory board must then dismiss him (st. 3). One act, the conditions cross
(the comparison situations), no clause says which prevails: the conflict is genuine if the Agency determines
the open term so (the hypotheses). -/
theorem conflict (h : necessary.Holds witness) (hn : necessary.Holds noAdministrator) :
    GenuineConflict retain withdrawManagement :=
  ⟨witness,
    ⟨retain_applies rfl h, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      ⟨.keptOnBoard, rfl, fun e => e rfl⟩⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noAdministrator) ⟨rfl, hn⟩ (fun h => by
        rcases h with e | e | e <;> exact Bool.noConfusion e))
      (not_moreSpecific_of (t := temporary) (Or.inr (Or.inl rfl)) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- The same for a member of the supervisory board (čl. 62 st. 1 tač. 4). -/
theorem conflict_supervisory (h : necessary.Holds witness) (hn : necessary.Holds noAdministrator) :
    GenuineConflict retain withdrawSupervisory :=
  ⟨witness,
    ⟨retain_applies rfl h, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      ⟨.keptOnBoard, rfl, fun e => e rfl⟩⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noAdministrator) ⟨rfl, hn⟩ (fun h => by
        rcases h with e | e <;> exact Bool.noConfusion e))
      (not_moreSpecific_of (t := temporary) (Or.inr rfl) (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0112
