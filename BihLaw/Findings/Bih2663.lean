import BihLaw.Findings.Bih2662

/-!
# BIH-2663: a member of the police board of Unsko-sanski kanton convicted of a criminal offence, or the director of the police fined for one, must be dismissed (Zakon o policijskim službenicima Unsko-sanskog kantona čl. 125b st. 4 tač. a with čl. 125 st. 4 tač. f; čl. 62 tač. e) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a)

Formalized in MH-1935, with the shared model of BIH-2662 (`BihLaw/Findings/Bih2662.lean`: the federal norm, the common questions, the priority question, the readings not taken).

**The cantonal law.** Zakon o policijskim službenicima Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 27/24 (official consolidated text of 14/06 with its
amendments to 8/24). `inForce` is the day 14/06 entered into force, 13. 9. 2006; no rule used here turns on it.
* čl. 125b st. 4: 'Vlada Kantona će na prijedlog ministra razriješiti policijski odbor ili člana policijskog odbora ako: a) prestane ispunjavati neki od uvjeta iz člana 125.
  ovog Zakona'. Čl. 125 st. 4: 'Član policijskog odbora može biti svaka osoba koja: … f) nije osuđivano za krivično djelo'.
* čl. 62: 'Nadležni organ koji imenuje direktora Uprave policije razriješit će ga sa dužnosti prije isteka mandata: … e) ukoliko je njemu izrečena pravomoćna kazna za krivično
  djelo.' For an officer's employment čl. 122 asks for a prison sentence.

**The board member** carries the finding. 'prestane ispunjavati' covers a conviction during the mandate: the person was not convicted when appointed and is so now. 'osuđivano'
covers a fine and a suspended sentence (a court admonition is left out, as in BIH-1792). The police board is an independent body set up by the Government that decides on complaints
(čl. 124, 125 st. 1), so membership is a function in a body of authority (KZ čl. 118 st. 1 tač. a). `procedureOpen`: the minister has proposed the dismissal.

**The director** is weaker. The canton's Zakon o unutrašnjim poslovima (13/16, 16/17, 8/24) has the independent board propose the dismissal 'ukoliko je izrečena pravomoćna kazna zatvora
za krivično djelo' (čl. 51 tač. g), and lets the Government refuse a proposal (čl. 52 st. 2). After a fine that law gives the board no ground to propose. It does not say that čl. 62 no
longer applies, and čl. 62 names no proposal, so čl. 62 tač. e is modelled as it stands (`conflict_director`). Whoever holds that čl. 51 is the later and complete list of grounds loses
the director's part, not the finding.
-/

namespace BihLaw.Findings.Bih2663

open BihLaw Bih1792 Bih2662

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article := article }

/-- USK čl. 125b st. 4 tač. a with čl. 125 st. 4 tač. f (quoted above). Conditions: member of the police board; convicted of a criminal offence during the mandate; the minister's
proposal. Compliant: the Government dismisses the member because of it. -/
def board : Norm Holder Measure :=
  loss (cantonalSource "čl. 125b st. 4 tač. a") 20060913 [.policeBoardMember] Convicted
    (fun h => h.convictedBeforeHire = false ∧ h.procedureOpen = true)

/-- USK čl. 62 tač. e (quoted above). Conditions: director in office; a punishment imposed by a final judgment, a fine included. -/
def director : Norm Holder Measure :=
  loss (cantonalSource "čl. 62 tač. e") 20060913 [.policeDirector] Punished (fun _ => True)

/-- The witness in words: a member of the police board, an adult not convicted when appointed, is fined for theft (KZ čl. 286 st. 1); the judgment is final and the minister proposes the
dismissal. Čl. 125b st. 4 tač. a orders the Government to dismiss the member; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict federal board :=
  ⟨justConvicted .policeBoardMember .theft .fine,
    genuineAt "Unsko-sanski" rfl _ ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨rfl, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

/-- The same member with a suspended sentence (KZ čl. 62 st. 3: up to two years of prison fixed). -/
theorem conflict_suspended : GenuineConflict federal board :=
  ⟨justConvicted .policeBoardMember .theft .suspended,
    genuineAt "Unsko-sanski" rfl _ ⟨by decide, rfl, by simp [Convicted, justConvicted], ⟨rfl, rfl⟩, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

/-- The director fined for theft, if čl. 62 tač. e applies beside čl. 51 of the internal affairs law. -/
theorem conflict_director : GenuineConflict federal director :=
  ⟨justConvicted .policeDirector .theft .fine,
    genuineAt "Unsko-sanski" rfl _ ⟨by decide, rfl, trivial, trivial, justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

end BihLaw.Findings.Bih2663
