{{-- ==========================================================================
     Shared <head> content. Included by layouts/app and layouts/guest.
     ========================================================================== --}}
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="csrf-token" content="{{ csrf_token() }}">

{{-- Applies the saved theme + language BEFORE first paint (prevents a flash of
     the wrong theme / direction). Keep this inline; do not move it to a file. --}}
<script>
  (function () {
    try {
      var d = document.documentElement;
      var th = localStorage.getItem('bl_theme');
      if (!th) th = window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light';
      var l = localStorage.getItem('bl_lang') === 'ar' ? 'ar' : 'en';
      d.setAttribute('data-theme', th);
      d.setAttribute('lang', l);
      d.setAttribute('dir', l === 'ar' ? 'rtl' : 'ltr');
      if (localStorage.getItem('bl_sidebar') === 'collapsed') d.classList.add('sidebar-collapsed');
    } catch (e) {}
  })();
</script>

{{-- Fonts: Inter (body), Fraunces (English headings), Cairo (Arabic). --}}
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Cairo:wght@400;500;600;700&family=Fraunces:opsz,wght@9..144,600;9..144,700&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">

{{-- Material Symbols (icons). The FILL@0..1 axis is required: the favorite heart
     switches between outline and filled with font-variation-settings 'FILL'.
     To load only the icons you use, append:  &icon_names=home,search,...  (keep every icon name used in the views) --}}
<link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:FILL@0..1" rel="stylesheet">

{{-- THEME FILE: edit colors in this file. --}}
<link rel="stylesheet" href="{{ asset('css/theme.css') }}">
