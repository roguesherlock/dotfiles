// A lightweight approximation of Kitty's cursor trail for Ghostty.
//
// Ghostty only exposes the current and previous cursor positions, so this
// animates a single soft trail between those positions rather than keeping a
// history of older cursor locations. It also cannot reproduce Kitty's 3 ms
// previous-position dwell filter because that timestamp is not exposed.

// Match the cursor_trail_start_threshold value in kitty.conf.
const float TRAIL_START_THRESHOLD = 1.0;

// Match Kitty's default cursor_trail_decay range, in seconds. Longer jumps use
// more of the range so they remain easy to follow.
const float DECAY_MIN = 0.10;
const float DECAY_MAX = 0.40;
const float MAX_DECAY_DISTANCE = 18.0;

const float TRAIL_RADIUS = 0.46;
const float TRAIL_OPACITY = 0.82;
const float TAIL_OPACITY = 0.24;

vec2 cursorCenter(vec4 cursor) {
    // Cursor positions use the upper-left corner while fragment coordinates
    // use a lower-left origin.
    return vec2(cursor.x + cursor.z * 0.5, cursor.y - cursor.w * 0.5);
}

vec2 estimatedCellSize(vec2 cursorSize, int cursorStyle) {
    // Ghostty exposes the cursor glyph bounds, not the terminal cell bounds.
    // Blocks already fill a cell. For bars and underlines, estimate the missing
    // cell dimension from a typical monospace 1:2 aspect ratio so the threshold
    // still means roughly three cells instead of three cursor-thickness pixels.
    if (cursorStyle == CURSORSTYLE_BAR) {
        return vec2(max(cursorSize.y * 0.5, cursorSize.x), cursorSize.y);
    }
    if (cursorStyle == CURSORSTYLE_UNDERLINE) {
        return vec2(cursorSize.x, max(cursorSize.x * 2.0, cursorSize.y));
    }
    return cursorSize;
}

float easeOutCubic(float progress) {
    float remaining = 1.0 - progress;
    return 1.0 - remaining * remaining * remaining;
}

void mainImage(out vec4 fragColor, in vec2 fragCoord) {
    vec2 uv = fragCoord / iResolution.xy;
    vec4 terminalColor = texture(iChannel0, uv);
    fragColor = terminalColor;

    // Avoid stale cursor data when the cursor is hidden or the surface is not
    // focused. These uniforms are ints in Ghostty's injected shader prefix.
    if (
        iCursorVisible == 0 ||
        iFocus == 0 ||
        iCurrentCursorStyle == CURSORSTYLE_LOCK
    ) {
        return;
    }

    vec2 cursorSize = max(iCurrentCursor.zw, vec2(1.0));
    vec2 previousCursorSize = max(iPreviousCursor.zw, vec2(1.0));
    vec2 cellSize = max(
        estimatedCellSize(cursorSize, iCurrentCursorStyle),
        estimatedCellSize(previousCursorSize, iPreviousCursorStyle)
    );
    vec2 currentCenter = cursorCenter(iCurrentCursor);
    vec2 previousCenter = cursorCenter(iPreviousCursor);
    vec2 cursorDelta = (currentCenter - previousCenter) / cellSize;

    float jumpDistance = length(cursorDelta);
    float jumpAxisDistance = max(abs(cursorDelta.x), abs(cursorDelta.y));

    // Like Kitty, ignore ordinary typing and other small cursor movements.
    if (jumpAxisDistance < TRAIL_START_THRESHOLD) {
        return;
    }

    float durationMix = smoothstep(
        TRAIL_START_THRESHOLD,
        MAX_DECAY_DISTANCE,
        jumpDistance
    );
    float duration = mix(DECAY_MIN, DECAY_MAX, durationMix);
    float progress = clamp((iTime - iTimeCursorChange) / duration, 0.0, 1.0);

    if (progress >= 1.0) {
        return;
    }

    // Pull the tail toward the real cursor. The terminal texture already
    // contains Ghostty's cursor, so this shader only needs to draw the trail.
    vec2 tailCenter = mix(previousCenter, currentCenter, easeOutCubic(progress));
    vec2 fragmentInCells = fragCoord / cursorSize;
    vec2 tailInCells = tailCenter / cursorSize;
    vec2 headInCells = currentCenter / cursorSize;
    vec2 trailVector = headInCells - tailInCells;
    float trailLengthSquared = max(dot(trailVector, trailVector), 0.0001);
    float alongTrail = clamp(
        dot(fragmentInCells - tailInCells, trailVector) / trailLengthSquared,
        0.0,
        1.0
    );
    vec2 nearestPoint = tailInCells + trailVector * alongTrail;
    float distanceToTrail = length(fragmentInCells - nearestPoint);

    float antialiasWidth = 1.5 / min(cursorSize.x, cursorSize.y);
    float trailMask = 1.0 - smoothstep(
        TRAIL_RADIUS - antialiasWidth,
        TRAIL_RADIUS + antialiasWidth,
        distanceToTrail
    );

    float longitudinalOpacity = mix(TAIL_OPACITY, 1.0, alongTrail);
    float lifetimeOpacity = pow(1.0 - progress, 0.35);
    float alpha = trailMask * longitudinalOpacity * lifetimeOpacity;
    alpha *= TRAIL_OPACITY * iCurrentCursorColor.a;

    // Do not paint over the glyph inside Ghostty's real cursor.
    vec2 currentLocal = abs((fragCoord - currentCenter) / cursorSize);
    if (all(lessThanEqual(currentLocal, vec2(0.5)))) {
        alpha = 0.0;
    }

    fragColor.rgb = mix(terminalColor.rgb, iCurrentCursorColor.rgb, alpha);
}
