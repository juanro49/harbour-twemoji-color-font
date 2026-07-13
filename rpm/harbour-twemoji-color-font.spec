Name: twemoji-color-font
Summary: Twitter Color Emoji font for SailfishOS
Version: 17.0.3
Release: 1
License: CC-BY-4.0 and MIT
Group: System/Fonts
Url: https://github.com/jdecked/twemoji
Source0: %{name}-%{version}.tar.bz2
BuildArch: noarch

# Providings for system compatibility
Provides: twemoji-fonts = %{version}
Provides: emoji-fonts

%description
A color emoji font built from the Twitter Emoji for Everyone artwork (v%{version}).
Optimized for SailfishOS with SVG and CBDT color tables for full compatibility
across system apps, Firefox, and Webkit browsers.

%prep
%setup -q

%build
# The font must be pre-built using ./build_native.sh on the host
if [ ! -f TwitterColorEmoji-SVGinOT.ttf ]; then
    echo "ERROR: TwitterColorEmoji-SVGinOT.ttf not found."
    echo "Please run 'make font' or './build_native.sh' before building the RPM."
    exit 1
fi

%install
rm -rf %{buildroot}

# Install Fontconfig rule
install -D -p -m 644 rpm/56-twemoji-color.conf %{buildroot}%{_sysconfdir}/fonts/conf.d/56-twemoji-color.conf

# Install TTF Font
install -D -p -m 644 TwitterColorEmoji-SVGinOT.ttf %{buildroot}%{_datadir}/fonts/emoji/TwitterColorEmoji-SVGinOT.ttf

# Install Licenses
install -D -p -m 644 twemoji/LICENSE-GRAPHICS %{buildroot}%{_datadir}/fonts/emoji/LICENSE-GRAPHICS
install -D -p -m 644 LICENSE %{buildroot}%{_datadir}/fonts/emoji/LICENSE

%post
# Update font cache after installation
%{_bindir}/fc-cache -f %{_datadir}/fonts/emoji || :

%postun
# Update font cache after removal
%{_bindir}/fc-cache -f %{_datadir}/fonts/emoji || :

%files
%defattr(-,root,root,-)
%config %{_sysconfdir}/fonts/conf.d/56-twemoji-color.conf
%{_datadir}/fonts/emoji/LICENSE-GRAPHICS
%{_datadir}/fonts/emoji/LICENSE
%{_datadir}/fonts/emoji/TwitterColorEmoji-SVGinOT.ttf
