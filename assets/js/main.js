/*
	Olivia's WonderLand - page behaviour (no dependencies).

	- Turns the <article class="panel"> blocks into tabs driven by the URL hash,
	  so #home, #work, #blog, #photography and #contact are shareable links.
	- A hash that points inside a panel (e.g. #data-mixture, #pub-doge) opens that panel
	  and scrolls to the element.
	- Photo albums are folded by CSS (:target); this script only marks the open
	  album's cover and lets a second click on that cover fold it again.
	- Loads the Calendly scheduler only when the Contact panel is first opened.
*/

(function() {

	'use strict';

	var panels = Array.prototype.slice.call(document.querySelectorAll('.panel')),
		navLinks = Array.prototype.slice.call(document.querySelectorAll('.nav-link[href^="#"]')),
		albumLinks = Array.prototype.slice.call(document.querySelectorAll('.album[href^="#"]')),
		calendlyRequested = false;

	if (panels.length === 0)
		return;

	// Work out which panel (and which element inside it) a hash refers to.
		function resolve(hash) {

			var id = '', el = null, panel = null;

			try {
				id = decodeURIComponent((hash || '').replace(/^#/, ''));
			}
			catch (e) {
				id = '';
			}

			if (id)
				el = document.getElementById(id);

			if (el)
				panel = el.closest('.panel');

			// Unknown hash? Fall back to the first panel.
				if (!panel)
					return { panel: panels[0], target: null };

			return { panel: panel, target: (el === panel ? null : el) };

		}

	// Show the panel for a hash.
		function show(hash, isInitial) {

			var r = resolve(hash),
				changed = !r.panel.classList.contains('is-active');

			panels.forEach(function(panel) {
				panel.classList.toggle('is-active', panel === r.panel);
			});

			navLinks.forEach(function(link) {

				if (link.getAttribute('href') === '#' + r.panel.id) {
					link.classList.add('is-active');
					link.setAttribute('aria-current', 'page');
				}
				else {
					link.classList.remove('is-active');
					link.removeAttribute('aria-current');
				}

			});

			// Photo albums: mark the cover whose album is open (CSS shows the album itself via :target).
				albumLinks.forEach(function(link) {

					if (r.target && link.getAttribute('href') === '#' + r.target.id)
						link.setAttribute('aria-current', 'true');
					else
						link.removeAttribute('aria-current');

				});

			if (r.panel.getAttribute('data-title'))
				document.title = r.panel.getAttribute('data-title');

			if (r.panel.id === 'contact')
				loadCalendly();

			if (r.target)
				r.target.scrollIntoView({ behavior: (changed ? 'auto' : 'smooth'), block: 'start' });
			else if (changed && !isInitial)
				window.scrollTo(0, 0);

		}

	// Calendly inline widget, loaded on demand.
		function loadCalendly() {

			var box = document.getElementById('calendly'),
				url, script;

			if (calendlyRequested || !box)
				return;

			calendlyRequested = true;
			url = box.getAttribute('data-url');

			script = document.createElement('script');
			script.src = 'https://assets.calendly.com/assets/external/widget.js';
			script.async = true;

			script.onload = function() {

				if (!window.Calendly)
					return script.onerror();

				box.textContent = '';
				window.Calendly.initInlineWidget({ url: url, parentElement: box });

			};

			script.onerror = function() {

				var note = document.createElement('p'),
					link = document.createElement('a');

				note.className = 'calendly-note';
				note.textContent = 'The scheduler could not be loaded here. ';

				link.href = url;
				link.target = '_blank';
				link.rel = 'noopener';
				link.textContent = 'Open it on Calendly instead.';

				note.appendChild(link);
				box.textContent = '';
				box.appendChild(note);

			};

			document.head.appendChild(script);

		}

	// Photo albums: clicking the cover of the album that is already open folds it again.
		albumLinks.forEach(function(link) {

			link.addEventListener('click', function(event) {

				var panel = link.closest('.panel');

				if (link.getAttribute('aria-current') !== 'true' || !panel)
					return;

				event.preventDefault();
				window.location.hash = '#' + panel.id;

			});

		});

	// Footer year.
		(function() {

			var year = document.getElementById('year');

			if (year)
				year.textContent = String(new Date().getFullYear());

		})();

	// Go.
		window.addEventListener('hashchange', function() {
			show(window.location.hash, false);
		});

		show(window.location.hash, true);

})();
