function isit = is_matlab

v1 = ver('matlab');

if( numel(v1) > 0 && strcmpi(v1.Name, 'matlab') )
   isit = true;
else
   isit = false;
end
