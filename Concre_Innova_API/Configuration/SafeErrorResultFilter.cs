using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Filters;

namespace Concre_Innova_API.Configuration;

public class SafeErrorResultFilter : IResultFilter
{
    public void OnResultExecuting(ResultExecutingContext context)
    {
        if (context.Result is not ObjectResult { Value: { } value } result) return;
        if (value.GetType().GetProperty("Codigo")?.GetValue(value) is int code && code < 0)
        {
            result.Value = new { codigo = -1, mensaje = "No fue posible completar la operación. Intenta nuevamente." };
            result.StatusCode = StatusCodes.Status500InternalServerError;
        }
    }
    public void OnResultExecuted(ResultExecutedContext context) { }
}
