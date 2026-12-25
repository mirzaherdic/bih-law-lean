import BihLaw.Defeasible

/-!
# BIH-1698, cross-check (MH-1511)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A copy of the identity card of an entrepreneur who registers as an excise payer: the state Zakon o ličnoj karti čl. 3 st. 7
lets it be asked for only in citizenship revision or loss, or where a law prescribes it; the Pravilnik o registraciji i upisu
u Jedinstveni registar obveznika indirektnih poreza čl. 15 st. 1 tač. b alineja 3 requires it.

Read for a law that prescribes the copy: the Zakon o akcizama. Čl. 13 st. 2 and 3 only refer to 'propisima koji reguliraju taj
upis' and let the Governing Board prescribe the conditions of registration; no provision of it names the identity card.
-/

namespace BihLaw.Findings.Bih1698CrossCheck

/-- A request for registration as an excise payer. -/
structure Registration where
  /-- 'obveznik akcize' (rulebook čl. 4 tač. d, Zakon o akcizama čl. 12 and 13) -/
  excisePayer : Bool
  /-- 'fizičko lice-preduzetnik', not a legal person -/
  entrepreneur : Bool
  /-- the entrepreneur is a 'državljanin BiH' with an identity card; for a foreigner the rulebook asks for the residence
  document and passport (tač. e alineja 2) -/
  citizenWithIdCard : Bool
  /-- the procedure is one 'revizije ili prestanka državljanstva BiH' -/
  citizenshipRevisionOrLoss : Bool
  /-- a law (not a bylaw) prescribes that a copy of the identity card be given in this procedure -/
  copyPrescribedByLaw : Bool

/-- In which form the Indirect Taxation Authority asks for the identity card. -/
structure Demand where
  /-- 'fotokopija uz predočenje originala' -/
  plainCopyWithOriginal : Bool
  /-- 'ovjerena fotokopija' -/
  certifiedCopy : Bool
  /-- the card is only shown -/
  shownOnly : Bool

/-- A copy is asked for, in either form. -/
def Demand.idCardCopy (c : Demand) : Bool := c.plainCopyWithOriginal || c.certifiedCopy

/-- čl. 3 st. 7: 'Od državljanina BiH može se tražiti kopija lične karte, samo u postupku revizije ili prestanka
državljanstva BiH i kada je to zakonom propisano.' The 'samo' forbids asking for a copy in every other case. 'I kada' is
read as a second allowed case (the reading that forbids less; read as a further condition of the first, the ban is wider and the
conflict the same). 'Zakonom' is a law, not a rulebook or decision. The law excepts no body or procedure. In force from 18/12. -/
def idCardLaw : Norm Registration Demand :=
  { source :=
      { jurisdiction := .state, rank := .law, act := "Zakon o ličnoj karti državljana Bosne i Hercegovine",
        gazette := "Službeni glasnik BiH 32/01, 16/02, 32/07, 53/07, 56/08, 18/12", article := "čl. 3 st. 7" }
    scope := fun s => s.citizenWithIdCard = true
    deontic := .duty fun s c => c.idCardCopy = true →
      s.citizenshipRevisionOrLoss = true ∨ s.copyPrescribedByLaw = true }

/-- čl. 15 st. 1: 'Obveznik akcize uz zahtjev podnosi u fotokopiji uz predočenje originala ili ovjerenoj fotokopiji,
sljedeću dokumentaciju: … b) fizičko lice-preduzetnik … 3) ličnu kartu fizičkog lica-preduzetnika'. Čl. 16 st. 1: 'Podnosilac
zahtjeva dužan je priložiti propisanu dokumentaciju … u fotokopiji uz predočenje originala ili ovjerenoj fotokopiji.' Both forms
are copies; showing the card alone is not enough. -/
def rulebook : Norm Registration Demand :=
  { source :=
      { jurisdiction := .state, rank := .bylaw,
        act := "Pravilnik o registraciji i upisu u Jedinstveni registar obveznika indirektnih poreza",
        gazette := "Službeni glasnik BiH 51/12, 68/16", article := "čl. 15 st. 1 tač. b" }
    enacted := 20120711
    scope := fun s => s.excisePayer = true ∧ s.entrepreneur = true ∧ s.citizenWithIdCard = true
    deontic := .duty fun _ c => c.plainCopyWithOriginal = true ∨ c.certifiedCopy = true }

/-- A citizen of BiH who as an entrepreneur produces alcoholic drinks and registers before starting. -/
def distiller : Registration :=
  { excisePayer := true, entrepreneur := true, citizenWithIdCard := true, citizenshipRevisionOrLoss := false,
    copyPrescribedByLaw := false }

/-- The rulebook requires a copy of the entrepreneur's identity card in one of two forms; the law forbids asking for either. -/
theorem conflict : GenuineConflict idCardLaw rulebook := by
  refine ⟨distiller, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have := h1 (by rcases h2 with h | h <;> simp [Demand.idCardCopy, h])
  simp [distiller] at this

/-- Control: if a law prescribed the copy in this procedure, nothing would collide. -/
theorem no_collision_if_law_prescribes (s : Registration) (h : s.copyPrescribedByLaw = true) :
    ¬ Collide idCardLaw rulebook s :=
  fun hc => hc.2.2 ⟨true, false, false⟩ ⟨fun _ => .inr h, .inl rfl⟩

end BihLaw.Findings.Bih1698CrossCheck
