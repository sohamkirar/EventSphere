/**
 * EventSphere — Interactive 3D Coverflow Carousel, Live Countdowns & Micro-Interactions
 * Respects prefers-reduced-motion. Zero heavy dependencies.
 */
(function () {
    'use strict';

    const prefersReducedMotion = window.matchMedia &&
        window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    // ─── 1. Cinematic Hero — lazy-load bg photo with scale-in ───────────────
    function initHeroBg() {
        const photoBg = document.querySelector('.es-hero-bg-photo');
        if (!photoBg) return;
        // After the photo loads (or immediately if cached), trigger the scale-in
        const img = new Image();
        img.onload = () => photoBg.classList.add('is-loaded');
        img.onerror = () => photoBg.classList.add('is-loaded');
        img.src = 'https://images.unsplash.com/photo-1540575467063-178a50c2df87?w=1920&q=80';
        // If already cached it loads synchronously
        if (img.complete) photoBg.classList.add('is-loaded');
    }

    // ─── 2. Floating Navbar scroll state ───────────────────────────────────
    const navbar = document.getElementById('esNavbar');
    if (navbar) {
        const onScroll = () => {
            navbar.classList.toggle('is-scrolled', window.scrollY > 24);
        };
        window.addEventListener('scroll', onScroll, { passive: true });
        onScroll();
    }

    // ─── 3. Real-time Event Countdowns ────────────────────────────────────
    function initCountdowns() {
        const nodes = document.querySelectorAll('[data-countdown]');
        if (!nodes.length) return;

        function updateAll() {
            const now = Date.now();
            nodes.forEach((container) => {
                const targetStr = container.getAttribute('data-countdown');
                if (!targetStr) return;
                const targetMs = Date.parse(targetStr);
                if (Number.isNaN(targetMs)) return;

                const remaining = targetMs - now;
                // If countdown expired, hide the whole block
                if (remaining <= 0) {
                    const wrap = container.closest('[data-countdown-block]');
                    if (wrap) wrap.style.display = 'none';
                    return;
                }

                let diff = remaining;
                const days    = Math.floor(diff / (1000 * 60 * 60 * 24)); diff -= days * (1000 * 60 * 60 * 24);
                const hours   = Math.floor(diff / (1000 * 60 * 60));       diff -= hours * (1000 * 60 * 60);
                const minutes = Math.floor(diff / (1000 * 60));            diff -= minutes * (1000 * 60);
                const seconds = Math.floor(diff / 1000);

                const pad = (n) => String(n).padStart(2, '0');
                const dEl = container.querySelector('[data-cd="days"]');
                const hEl = container.querySelector('[data-cd="hours"]');
                const mEl = container.querySelector('[data-cd="minutes"]');
                const sEl = container.querySelector('[data-cd="seconds"]');
                if (dEl) dEl.textContent = pad(days);
                if (hEl) hEl.textContent = pad(hours);
                if (mEl) mEl.textContent = pad(minutes);
                if (sEl) sEl.textContent = pad(seconds);
            });
        }

        updateAll();
        setInterval(updateAll, 1000);
    }

    // ─── 4. 3D Coverflow Carousel ──────────────────────────────────────────
    // 5-visible-card coverflow with photographic art, smooth transitions,
    // enlarged+glowing central card, perspective rotation on adjacent cards.
    function init3DCarousel() {
        const stage = document.getElementById('esCarouselStage');
        if (!stage) return;

        const cards = Array.from(stage.querySelectorAll('.es-carousel-card'));
        if (!cards.length) return;

        let activeIndex = 0;
        const prevBtn = document.getElementById('esCarouselPrev');
        const nextBtn = document.getElementById('esCarouselNext');

        // Coverflow config — 5 visible positions: -2, -1, 0, +1, +2
        const POSITIONS = [
            // { translateX (px), translateZ (px), rotateY (deg), scale, opacity }
            { x: -520, z: -260, ry: prefersReducedMotion ? 0 : 42,  scale: 0.68, opacity: 0.35 }, // -2
            { x: -270, z: -100, ry: prefersReducedMotion ? 0 : 22,  scale: 0.84, opacity: 0.65 }, // -1
            { x:    0, z:   60, ry: 0,                              scale: 1.08, opacity: 1.00 }, //  0 (center)
            { x:  270, z: -100, ry: prefersReducedMotion ? 0 : -22, scale: 0.84, opacity: 0.65 }, // +1
            { x:  520, z: -260, ry: prefersReducedMotion ? 0 : -42, scale: 0.68, opacity: 0.35 }, // +2
        ];

        function render() {
            const total = cards.length;
            cards.forEach((card, i) => {
                let offset = i - activeIndex;
                // Wrap for circular navigation
                if (total >= 3) {
                    if (offset > Math.floor(total / 2)) offset -= total;
                    if (offset < -Math.floor(total / 2)) offset += total;
                }

                const abs = Math.abs(offset);
                card.classList.toggle('is-active', offset === 0);

                // Hide cards beyond ±2
                if (abs > 2) {
                    card.style.opacity = '0';
                    card.style.pointerEvents = 'none';
                    card.style.zIndex = '0';
                    card.style.transform = `translateX(${offset > 0 ? 650 : -650}px) translateZ(-320px) scale(0.55)`;
                    return;
                }

                const pos = POSITIONS[offset + 2]; // map offset -2..+2 to index 0..4
                card.style.opacity = String(pos.opacity);
                card.style.pointerEvents = offset === 0 ? 'auto' : 'auto';
                card.style.zIndex = String(10 - abs);
                card.style.transform =
                    `translateX(${pos.x}px) translateZ(${pos.z}px) rotateY(${pos.ry}deg) scale(${pos.scale})`;

                // Set aria-hidden on non-active
                card.setAttribute('aria-hidden', offset !== 0 ? 'true' : 'false');
                card.setAttribute('tabindex', offset === 0 ? '0' : '-1');
            });
        }

        function go(delta) {
            activeIndex = (activeIndex + delta + cards.length) % cards.length;
            render();
        }

        if (prevBtn) prevBtn.addEventListener('click', () => go(-1));
        if (nextBtn) nextBtn.addEventListener('click', () => go(1));

        // Click non-active card → bring it to center
        cards.forEach((card, idx) => {
            card.addEventListener('click', (e) => {
                if (idx !== activeIndex) {
                    e.preventDefault();
                    activeIndex = idx;
                    render();
                }
            });
        });

        // Keyboard navigation
        stage.addEventListener('keydown', (e) => {
            if (e.key === 'ArrowLeft')  { e.preventDefault(); go(-1); }
            if (e.key === 'ArrowRight') { e.preventDefault(); go(1);  }
        });

        // Touch / pointer swipe
        let touchStartX = null;
        stage.addEventListener('touchstart',  (e) => { touchStartX = e.touches[0].clientX; }, { passive: true });
        stage.addEventListener('touchend',    (e) => {
            if (touchStartX === null) return;
            const dx = e.changedTouches[0].clientX - touchStartX;
            if (Math.abs(dx) > 40) go(dx < 0 ? 1 : -1);
            touchStartX = null;
        }, { passive: true });

        // Mouse drag
        let dragStartX = null;
        stage.addEventListener('mousedown', (e) => { dragStartX = e.clientX; });
        stage.addEventListener('mouseup',   (e) => {
            if (dragStartX === null) return;
            const dx = e.clientX - dragStartX;
            if (Math.abs(dx) > 50) go(dx < 0 ? 1 : -1);
            dragStartX = null;
        });

        // Auto-advance every 5s (pause on hover / focus)
        let autoTimer = null;
        function startAuto() {
            if (prefersReducedMotion || cards.length <= 1) return;
            autoTimer = setInterval(() => go(1), 5000);
        }
        function stopAuto() {
            if (autoTimer) { clearInterval(autoTimer); autoTimer = null; }
        }
        stage.addEventListener('mouseenter', stopAuto);
        stage.addEventListener('mouseleave', startAuto);
        stage.addEventListener('focusin',    stopAuto);
        stage.addEventListener('focusout',   startAuto);

        render();
        startAuto();
    }

    // ─── 5. Subtle 3D Pointer Tilt ─────────────────────────────────────────
    function init3DTilt() {
        if (prefersReducedMotion) return;
        const tiltTargets = document.querySelectorAll('[data-es-tilt]');
        tiltTargets.forEach((el) => {
            el.addEventListener('mousemove', (e) => {
                const rect = el.getBoundingClientRect();
                const x = (e.clientX - rect.left) / rect.width - 0.5;
                const y = (e.clientY - rect.top) / rect.height - 0.5;
                el.style.transform = `rotateY(${x * 12}deg) rotateX(${-y * 10}deg)`;
            });
            el.addEventListener('mouseleave', () => {
                el.style.transform = 'rotateY(0deg) rotateX(0deg)';
            });
        });
    }

    // ─── 6. Scroll Reveal Observer ─────────────────────────────────────────
    function initScrollReveal() {
        const targets = document.querySelectorAll('.es-reveal');
        if (!targets.length) return;
        if (prefersReducedMotion || !('IntersectionObserver' in window)) {
            targets.forEach((t) => t.classList.add('is-visible'));
            return;
        }
        const obs = new IntersectionObserver((entries) => {
            entries.forEach((entry) => {
                if (entry.isIntersecting) {
                    entry.target.classList.add('is-visible');
                    obs.unobserve(entry.target);
                }
            });
        }, { threshold: 0.10, rootMargin: '0px 0px -40px 0px' });
        targets.forEach((t) => obs.observe(t));
    }

    // ─── 7. Stagger Reveal for grids ───────────────────────────────────────
    function initStaggerReveal() {
        const groups = document.querySelectorAll('.es-reveal-stagger');
        if (!groups.length) return;
        if (prefersReducedMotion || !('IntersectionObserver' in window)) {
            groups.forEach((g) => g.querySelectorAll('.es-reveal').forEach((c) => c.classList.add('is-visible')));
            return;
        }
        groups.forEach((group) => {
            const children = group.querySelectorAll('.es-reveal');
            const obs = new IntersectionObserver((entries) => {
                entries.forEach((entry) => {
                    if (entry.isIntersecting) {
                        children.forEach((c, i) => {
                            setTimeout(() => c.classList.add('is-visible'), i * 70);
                        });
                        obs.unobserve(entry.target);
                    }
                });
            }, { threshold: 0.08 });
            obs.observe(group);
        });
    }

    // ─── 8. Stat Counter Animation ─────────────────────────────────────────
    function initStatCounters() {
        if (prefersReducedMotion) return;
        const stats = document.querySelectorAll('[data-es-count]');
        if (!stats.length || !('IntersectionObserver' in window)) return;

        const obs = new IntersectionObserver((entries) => {
            entries.forEach((entry) => {
                if (!entry.isIntersecting) return;
                const el = entry.target;
                const target = parseInt(el.getAttribute('data-es-count'), 10);
                if (isNaN(target) || target === 0) return;
                obs.unobserve(el);
                const duration = 1200;
                const start = performance.now();
                const startVal = 0;
                function step(now) {
                    const p = Math.min((now - start) / duration, 1);
                    const eased = 1 - Math.pow(1 - p, 3); // ease-out cubic
                    el.textContent = Math.round(startVal + (target - startVal) * eased);
                    if (p < 1) requestAnimationFrame(step);
                }
                requestAnimationFrame(step);
            });
        }, { threshold: 0.5 });

        stats.forEach((el) => obs.observe(el));
    }

    // ─── 9. Trending thumb lazy category tinting ───────────────────────────
    function initTrendingThumbs() {
        const thumbs = document.querySelectorAll('[data-category-thumb]');
        const bgMap = {
            'CONCERT':    "url('https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=120&q=70')",
            'SPORTS':     "url('https://images.unsplash.com/photo-1540747913346-19212a4a0cce?w=120&q=70')",
            'TECHNOLOGY': "url('https://images.unsplash.com/photo-1485827404703-89b55fcc595e?w=120&q=70')",
            'EDUCATION':  "url('https://images.unsplash.com/photo-1524178232363-1fb2b075b655?w=120&q=70')",
            'FESTIVAL':   "url('https://images.unsplash.com/photo-1492684223066-81342ee5ff30?w=120&q=70')",
        };
        thumbs.forEach((thumb) => {
            const cat = (thumb.getAttribute('data-category-thumb') || '').toUpperCase();
            if (bgMap[cat]) thumb.style.backgroundImage = bgMap[cat];
        });
    }

    // ─── Init all on DOMContentLoaded ──────────────────────────────────────
    document.addEventListener('DOMContentLoaded', () => {
        initHeroBg();
        initCountdowns();
        init3DCarousel();
        init3DTilt();
        initScrollReveal();
        initStaggerReveal();
        initStatCounters();
        initTrendingThumbs();
    });
})();
