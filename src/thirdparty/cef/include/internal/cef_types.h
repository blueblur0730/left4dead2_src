// Copyright notice: compatibility shim added for the local build.
//
// The leaked/archived Left 4 Dead 2 tree only carries the CEF client code
// (vgui2/chromehtml, vgui2/vgui_controls/html.cpp); the matching Chromium
// Embedded Framework headers are not part of the archive.
//
// html.cpp only needs the legacy cursor-type enumerators.  They are the
// mouse cursor values of the Chromium of that era (WebCursorInfo::Type,
// later exposed by CEF as cef_cursor_type_t with the CT_ prefix).  The
// numeric values are kept in that order because html.cpp switches on the
// numeric cursor value carried by CMsgSetCursor.
//
// This is NOT the upstream cef_types.h.  It intentionally defines only the
// cursor enum instead of pretending to be the full CEF SDK; do not include
// it as a replacement for real CEF headers in other translation units.

#ifndef CEF_INCLUDE_INTERNAL_CEF_TYPES_H_
#define CEF_INCLUDE_INTERNAL_CEF_TYPES_H_
#pragma once

typedef enum {
  TypePointer = 0,
  TypeCross,
  TypeHand,
  TypeIBeam,
  TypeWait,
  TypeHelp,
  TypeEastResize,
  TypeNorthResize,
  TypeNorthEastResize,
  TypeNorthWestResize,
  TypeSouthResize,
  TypeSouthEastResize,
  TypeSouthWestResize,
  TypeNorthSouthResize,
  TypeEastWestResize,
  TypeNorthEastSouthWestResize,
  TypeNorthWestSouthEastResize,
  TypeColumnResize,
  TypeRowResize,
  TypeMiddlePanning,
  TypeEastPanning,
  TypeNorthPanning,
  TypeNorthEastPanning,
  TypeNorthWestPanning,
  TypeSouthPanning,
  TypeSouthEastPanning,
  TypeSouthWestPanning,
  TypeWestPanning,
  TypeMove,
  TypeVerticalText,
  TypeCell,
  TypeContextMenu,
  TypeAlias,
  TypeProgress,
  TypeNoDrop,
  TypeCopy,
  TypeNone,
  TypeNotAllowed,
  TypeZoomIn,
  TypeZoomOut,
  TypeCustom
} cef_mouse_cursor_type_t;

#endif  // CEF_INCLUDE_INTERNAL_CEF_TYPES_H_
