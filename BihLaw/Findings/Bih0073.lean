import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0073 (rejected): tender guarantee: exempted from the binding of the tender (ZJN čl. 58 st. 2) vs to be bound into the tender in a sealed folio, otherwise the tender is rejected (Pravilnik o formi garancije čl. 3 st. 1 and 3)

Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24; the corpus's consolidation, no
official consolidated text; čl. 58 and 68 st. 4 tač. b and i–j are as in 39/14) and the Agency's Pravilnik
o formi garancije za ozbiljnost ponude i izvršenje ugovora (Službeni glasnik BiH 90/14), adopted under ZJN
čl. 61 st. 6. Examined in MH-115.

The law: 'Ponuda mora biti čvrsto uvezana i sve strane ponude numerirane (izuzev dokaza o garanciji iz
stava (1) tačka b) ovog člana, te štampane literature, brošura, kataloga i sl.)' (čl. 58 st. 2). The
rulebook: the guarantee is submitted in the original, 'u zatvorenoj plastičnoj foliji … i uvezana u cjelinu
čini sastavni dio ponude' (čl. 3 st. 1); it must not be damaged 'bušenjem i sl.' because a punched guarantee
cannot be collected (st. 2); a tender whose guarantee is not submitted so is rejected (st. 3).

Why this is no conflict.
* Čl. 58 st. 2 imposes a duty (bind the tender, number its pages) and 'izuzev' takes the guarantee out of
  that duty; it does not give the tenderer a right to keep the guarantee loose against the form the
  Agency sets. A tender bound and numbered, with the guarantee unpunched and unnumbered in a sealed folio
  bound into it, meets both texts (`no_collision`). The folio is the means by which the guarantee is kept
  with the tender without punching it, which is what the exemption protects (rulebook čl. 3 st. 2).
* The law gives the Agency the forms of guarantees (čl. 61 st. 6), requires the tender documents to be
  prepared 'u skladu s odredbama ovog zakona i podzakonskim aktima' (čl. 53 st. 1), and requires the
  authority to reject a tender that 'nije potpuna i ne ispunjava zahtjeve iz tenderske dokumentacije'
  (čl. 68 st. 4 tač. i). No provision of the law forbids rejecting a tender whose guarantee does not have
  the prescribed form; čl. 61 st. 5 forbids rejecting a guarantee only because it was not issued in BiH.
  So the rulebook's čl. 3 st. 3 adds a duty to reject that the law permits; both can be honoured.
* Only if 'izuzev' were read as a permission to submit the guarantee loose would the two collide
  (`collides_only_as_permission`). That reading would equally give tenderers a right to submit
  'štampane literature, brošura, kataloga' loose against any tender documentation, which the sentence
  does not say.
-/

namespace BihLaw.Findings.Bih0073

/-- A tender requiring a tender guarantee (ZJN čl. 58 st. 1 tač. b, čl. 61 st. 2). -/
structure Tender where
  guaranteeRequired : Bool
  deriving Repr

/-- How the tenderer submits it. -/
structure Submission where
  /-- The tender is firmly bound. -/
  bound : Bool
  /-- Its pages are numbered. -/
  numbered : Bool
  /-- The original guarantee is in a sealed plastic folio. -/
  guaranteeInFolio : Bool
  /-- The folio is bound into the tender. -/
  folioBoundIn : Bool
  /-- The guarantee itself is punched, numbered or otherwise damaged. -/
  guaranteeDamaged : Bool
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o formi garancije za ozbiljnost ponude i izvršenje ugovora",
    gazette := "Službeni glasnik BiH 90/14", article }

/-- ZJN čl. 58 st. 2: "Ponuda mora biti čvrsto uvezana i sve strane ponude numerirane (izuzev dokaza o
garanciji iz stava (1) tačka b) ovog člana, te štampane literature, brošura, kataloga i sl.)."

Conditions encoded: every tender. Compliant: bound and numbered; the guarantee is excepted, so nothing is
required of it. -/
def binding : Norm Tender Submission :=
  { source := lawSource "čl. 58 st. 2"
    scope := fun _ => True
    deontic := .duty fun _ c => c.bound = true ∧ c.numbered = true }

/-- Pravilnik čl. 3 st. 1: "Garancija za ozbiljnost ponude dostavlja se u originalu, u zatvorenoj
plastičnoj foliji (…) i uvezana u cjelinu čini sastavni dio ponude." St. 2: "Garancija ne smije biti ni na
koji način oštećena (bušenjem i sl.) jer probušena ili oštećena garancija se ne može naplatiti." St. 3:
"Ukoliko garancija za ozbiljnost ponude nije dostavljena na propisan način, shodno stavu (1) ovog člana,
ugovorni organ je obavezan takvu ponudu odbaciti."

Conditions encoded: a tender guarantee is required. Compliant: in a sealed folio bound into the tender,
the guarantee undamaged. -/
def folio : Norm Tender Submission :=
  { source := rulebookSource "čl. 3 st. 1–3"
    scope := fun t => t.guaranteeRequired = true
    deontic := .duty fun _ c => c.guaranteeInFolio = true ∧ c.folioBoundIn = true ∧ c.guaranteeDamaged = false }

/-- A tender bound and numbered, with the unpunched guarantee in a sealed folio bound into it. -/
def both : Submission :=
  { bound := true, numbered := true, guaranteeInFolio := true, folioBoundIn := true, guaranteeDamaged := false }

/-- No tender is under both texts without a way to honour both: they never collide. -/
theorem no_collision (t : Tender) : ¬ Collide binding folio t := by
  intro ⟨_, _, h⟩
  exact h both ⟨⟨rfl, rfl⟩, ⟨rfl, rfl, rfl⟩⟩

/-- Hence no genuine conflict. -/
theorem not_genuine (t : Tender) : ¬ GenuineConflictAt binding folio t :=
  fun h => no_collision t h.1

/-- The reading the rejection sets aside: 'izuzev' as a permission to submit the guarantee loose (not in a
folio bound into the tender). -/
def looseAllowed : Norm Tender Submission :=
  { source := lawSource "čl. 58 st. 2 (read as a permission)"
    scope := fun t => t.guaranteeRequired = true
    deontic := .permission fun _ c => c.bound = true ∧ c.numbered = true ∧ c.folioBoundIn = false }

/-- Only on that reading would the texts collide. -/
theorem collides_only_as_permission : Collide looseAllowed folio { guaranteeRequired := true } :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    { both with folioBoundIn := false }, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩

end BihLaw.Findings.Bih0073
