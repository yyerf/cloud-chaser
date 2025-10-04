<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;
use App\Models\AuditLog as AuditLogModel;

class AuditLog
{
    /**
     * Handle an incoming request.
     *
     * @param  \Closure(\Illuminate\Http\Request): (\Symfony\Component\HttpFoundation\Response)  $next
     */
    public function handle(Request $request, Closure $next): Response
    {
        $response = $next($request);

        // Log sensitive actions
        $auditableActions = ['POST', 'PUT', 'DELETE'];

        if (in_array($request->method(), $auditableActions)) {
            AuditLogModel::create([
                'user_id' => $request->user()?->id,
                'action' => $request->method() . ' ' . $request->path(),
                'resource_type' => $this->getResourceType($request),
                'resource_id' => $this->getResourceId($request),
                'ip_address' => $request->ip(),
                'user_agent' => $request->userAgent(),
                'changes' => $request->all(),
            ]);
        }

        return $response;
    }

    private function getResourceType(Request $request): string
    {
        $segments = $request->segments();
        return $segments[1] ?? 'unknown';
    }

    private function getResourceId(Request $request): ?int
    {
        $segments = $request->segments();
        return is_numeric($segments[2] ?? null) ? (int)$segments[2] : null;
    }
}
