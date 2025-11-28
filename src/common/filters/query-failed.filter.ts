import {
    ArgumentsHost,
    Catch,
    ExceptionFilter,
    HttpStatus,
} from '@nestjs/common';
import { Response } from 'express';
import { QueryFailedError } from 'typeorm';

@Catch(QueryFailedError)
export class QueryFailedExceptionFilter implements ExceptionFilter {
  catch(exception: QueryFailedError, host: ArgumentsHost) {
    const ctx = host.switchToHttp();
    const response = ctx.getResponse<Response>();

    let message = 'Database query failed';
    let status = HttpStatus.INTERNAL_SERVER_ERROR;

    // Handle unique constraint violations
    if ((exception as any).code === '23505') {
      status = HttpStatus.CONFLICT;
      message = 'Resource already exists';
    }
    // Handle foreign key constraint violations
    else if ((exception as any).code === '23503') {
      status = HttpStatus.BAD_REQUEST;
      message = 'Referenced resource does not exist';
    }
    // Handle not null constraint violations
    else if ((exception as any).code === '23502') {
      status = HttpStatus.BAD_REQUEST;
      message = 'Required field is missing';
    }

    response.status(status).json({
      statusCode: status,
      timestamp: new Date().toISOString(),
      error: 'Database Error',
      message,
    });
  }
}
