/* =============================================================================
   CyberNexus Corp - Main JS
   ============================================================================= */

// Animación de "typing" en el hero
document.addEventListener('DOMContentLoaded', () => {
    
    // Smooth scroll para anchors
    document.querySelectorAll('a[href^="#"]').forEach(anchor => {
        anchor.addEventListener('click', function(e) {
            const target = document.querySelector(this.getAttribute('href'));
            if (target) {
                e.preventDefault();
                target.scrollIntoView({ behavior: 'smooth', block: 'start' });
            }
        });
    });
    
    // Reveal on scroll usando IntersectionObserver
    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                entry.target.style.opacity = '1';
                entry.target.style.transform = 'translateY(0)';
            }
        });
    }, { threshold: 0.1 });
    
    document.querySelectorAll('.service-card, .gallery-item, .comment, .stat').forEach(el => {
        el.style.opacity = '0';
        el.style.transform = 'translateY(20px)';
        el.style.transition = 'opacity 0.6s ease, transform 0.6s ease';
        observer.observe(el);
    });
    
    // Contador animado en stats
    document.querySelectorAll('.stat-value').forEach(el => {
        const target = parseInt(el.dataset.value);
        if (!target) return;
        
        let current = 0;
        const increment = target / 60;
        const updateCounter = () => {
            current += increment;
            if (current < target) {
                el.textContent = Math.floor(current).toLocaleString();
                requestAnimationFrame(updateCounter);
            } else {
                el.textContent = target.toLocaleString() + (el.dataset.suffix || '');
            }
        };
        
        const statObserver = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    updateCounter();
                    statObserver.unobserve(entry.target);
                }
            });
        });
        statObserver.observe(el);
    });
    
    // Year automático en footer
    const yearEl = document.getElementById('current-year');
    if (yearEl) yearEl.textContent = new Date().getFullYear();
});

// Easter egg en consola para los pentesters curiosos
console.log('%c CyberNexus Corp ', 'background: linear-gradient(135deg, #00e5ff, #ff2b8f); color: #0a0e14; font-size: 24px; font-weight: bold; padding: 8px 16px; border-radius: 4px;');
console.log('%c Powered by CyberNexus-Framework v2.4.1 ', 'color: #00e5ff; font-family: monospace; font-size: 12px;');
console.log('%c // TODO: Remove debug endpoints before production ', 'color: #ffd60a; font-family: monospace; font-size: 11px;');
