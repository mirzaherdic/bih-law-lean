import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0070: appeal against the tender documents: ten days from publication (ZJN čl. 101 st. 1 tač. a–b, 50/24) vs from the appellant's first download (Portal Uputstvo čl. 9 st. 2)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text) and the Agency's Uputstvo o uslovima i načinu objavljivanja obavještenja i
dostavljanja izvještaja o postupcima javnih nabavki na Portalu javnih nabavki (Službeni glasnik BiH
80/22), adopted under ZJN čl. 36 st. 2, 74 st. 3, 75 st. 1 and 90 st. 6. Formalized in MH-115.

The law sets the deadline for an appeal against the content of the tender documents at ten days 'od dana
objave tenderske dokumentacije' (čl. 101 st. 1 tač. a, second limb, as worded by 50/24 čl. 2, which
replaced 'preuzimanja' with 'objave') and against an amendment of them at ten days 'od dana objave
izmjene i/ili dopune' (tač. b, worded so by 59/22). The Uputstvo (čl. 9 st. 2) says that where a portal
user downloads the documents or the amendment more than once, 'rok za žalbu iz člana 101. stav (1)
tačka a) i b) Zakona računa se od prvog preuzimanja'.

Witness: tender documents published on the portal on day 1; an economic operator downloads them on day 5
and again on day 8. The law counts the ten days from day 1, the Uputstvo from day 5. An appeal lodged on
day 13 is late under the law (the contracting authority must reject it as untimely, čl. 100 st. 1–2, and
the appellant loses the ground, čl. 101 st. 7) and timely under the Uputstvo (`appeal_on_day_13`).

Modelling choices.
* The situation is one appeal against the content of the tender documents or of an amendment, in a
  procedure whose appeal deadlines are those of čl. 101 st. 1 (open, restricted, negotiated with notice,
  competitive dialogue). The competitive request (st. 5: five days 'od objave konkurentskog zahtjeva'),
  the negotiated procedure without notice (st. 4) and the direct agreement (st. 6, no appeal) are other
  procedures in the situation type; neither norm reaches them (the Uputstvo cites only st. 1 tač. a–b).
  The documents cannot be downloaded before they are published (Uputstvo čl. 8 st. 1–2, čl. 9 st. 1):
  both norms carry that condition alike.
* Conduct: the day from which the contracting authority counts the ten days when it decides whether the
  appeal is timely (čl. 100 st. 1). Both norms count ten days the same way; only the first day differs.
* The Uputstvo's bases (ZJN čl. 36 st. 2, 74 st. 3, 75 st. 1, 90 st. 6: form and manner of notices and
  reports) contain no clause on appeal deadlines, and neither text yields to the other.
-/

namespace BihLaw.Findings.Bih0070

/-- The procedure, as far as čl. 101 sets its appeal deadlines. -/
inductive Procedure where
  /-- A procedure whose appeals fall under čl. 101 st. 1 (open, restricted, negotiated with notice,
  competitive dialogue). -/
  | general
  /-- Competitive request for tenders (čl. 101 st. 5). -/
  | competitiveRequest
  /-- Negotiated procedure without notice, Annex II services (čl. 101 st. 4). -/
  | withoutNotice
  /-- Direct agreement (čl. 101 st. 6: no appeal). -/
  | directAgreement
  deriving Repr, DecidableEq

/-- What the appeal is against. -/
inductive Subject where
  /-- The content of the tender documents (čl. 101 st. 1 tač. a, second limb). -/
  | documents
  /-- The content of an amendment of them (tač. b). -/
  | amendment
  deriving Repr, DecidableEq

/-- An appeal against the tender documents or an amendment, by an operator who downloaded them. Days
are counted from any fixed origin. -/
structure Appeal where
  procedure : Procedure
  subject : Subject
  /-- The day the documents (or the amendment) were published on the portal. -/
  published : Nat
  /-- How many times the appellant downloaded them. -/
  downloads : Nat
  /-- The day of the appellant's first download. -/
  firstDownload : Nat
  deriving Repr

def lawAct : String := "Zakon o javnim nabavkama"

def uputstvoAct : String :=
  "Uputstvo o uslovima i načinu objavljivanja obavještenja i dostavljanja izvještaja o postupcima javnih nabavki na Portalu javnih nabavki"

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := lawAct,
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def uputstvoSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := uputstvoAct,
    gazette := "Službeni glasnik BiH 80/22", article }

/-- ZJN čl. 101 st. 1: "Žalba se izjavljuje: a) u roku od deset dana od dana objave obavještenja u
odnosu na podatke iz obavještenja o nabavci, odnosno u roku od deset dana od dana objave tenderske
dokumentacije na sadržaj tenderske dokumentacije; b) u roku od deset dana od dana objave izmjene i/ili
dopune tenderske dokumentacije u odnosu na sadržaj izmjene i/ili dopune tenderske dokumentacije;"

Conditions encoded: a procedure under st. 1 (not st. 4–6); an appeal on the content of the documents or
of an amendment (both subjects); the download not before publication. Compliant: the ten days counted
from the day of publication. -/
def lawDeadline : Norm Appeal Nat :=
  { source := lawSource "čl. 101 st. 1 tač. a–b"
    scope := fun a => a.procedure = .general ∧ a.published ≤ a.firstDownload
    deontic := .duty fun a day => day = a.published }

/-- Uputstvo čl. 9 st. 2: "Tenderska dokumentacija, izmjene i/ili dopune tenderske dokumentacije, mogu se
preuzeti više puta za isti postupak javne nabavke. Ako korisnik Portala preuzme tendersku dokumentaciju,
izmjene i/ili dopune tenderske dokumentacije, za isti postupak javne nabavke više puta, rok za žalbu iz
člana 101. stav (1) tačka a) i b) Zakona računa se od prvog preuzimanja tenderske dokumentacije, odnosno
izmjena i/ili dopuna tenderske dokumentacije."

Conditions encoded: the deadline of čl. 101 st. 1 tač. a–b (so a procedure under st. 1); the user
downloaded the documents (or the amendment) more than once; the download not before publication.
Compliant: the ten days counted from the first download. -/
def firstDownloadDeadline : Norm Appeal Nat :=
  { source := uputstvoSource "čl. 9 st. 2"
    scope := fun a => a.procedure = .general ∧ 2 ≤ a.downloads ∧ a.published ≤ a.firstDownload
    deontic := .duty fun a day => day = a.firstDownload }

/-- Witness: documents published on day 1 in an open procedure, downloaded by the appellant on days 5
and 8. -/
def witness : Appeal :=
  { procedure := .general, subject := .documents, published := 1, downloads := 2, firstDownload := 5 }

theorem collide : Collide lawDeadline firstDownloadDeadline witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    fun day ⟨h1, h5⟩ => by simp [witness] at h1 h5; omega⟩

/-- The witness in words: the documents of an open procedure are published on day 1; an operator
downloads them on day 5 and again on day 8 and appeals against their content. Čl. 101 st. 1 tač. a counts
its ten days from day 1; Uputstvo čl. 9 st. 2, the operator having downloaded more than once, from day 5.
No day is both. The Uputstvo is a bylaw of the law it contradicts and neither text yields to the other,
so no rule reconciles them (specialis and posterior do not reach across ranks): the collision is
genuine. -/
theorem conflict : GenuineConflict lawDeadline firstDownloadDeadline :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- What it means for the appellant: an appeal lodged on day 13 is out of time under the law (the ten
days from day 1 end on day 11) and in time under the Uputstvo (those from day 5 end on day 15). -/
theorem appeal_on_day_13 :
    witness.published + 10 < 13 ∧ 13 ≤ witness.firstDownload + 10 := by decide

/-- The same holds for an amendment of the documents (tač. b), the case the Uputstvo contradicted from
the day it was adopted: the law already counted from 'objave' there (59/22). -/
theorem conflict_amendment :
    GenuineConflictAt lawDeadline firstDownloadDeadline { witness with subject := .amendment } :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, by decide⟩,
    fun day ⟨h1, h5⟩ => by simp [witness] at h1 h5; omega⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the Uputstvo, wherever both govern. -/
theorem law_prevails (a : Appeal) (ha : lawDeadline.applies a) (hb : firstDownloadDeadline.applies a) :
    Prevails lawDeadline firstDownloadDeadline a :=
  (superior_beats_posterior (a := lawDeadline) (b := firstDownloadDeadline) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0070
