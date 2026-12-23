//========= Copyright Valve Corporation, All rights reserved. ============//
//
// Purpose: 
//
// $NoKeywords: $
//
//=============================================================================//
// system
#include <stdio.h>
#ifdef _XBOX
#include <ctype.h>
#endif

// Valve
#include "tier0/dbg.h"
#include "mathlib/mathlib.h"
#include "mathlib/vector.h"
#include "utlvector.h"
// The L4D2 mathlib headers leave a function-like clamp() macro behind, which
// collides with IVP_Inline_Math::clamp when building against that SDK.
#ifdef clamp
#undef clamp
#endif
#include "convert.h"
#include "commonmacros.h"

// vphysics
#include "vphysics_interface.h"
#include "vphysics_saverestore.h"
#include "vphysics_internal.h"
#include "physics_material.h"
#include "physics_environment.h"
#include "physics_object.h"

// ivp
#include "ivp_physics.hxx"
#include "ivp_core.hxx"
#include "ivp_templates.hxx"

// havok
